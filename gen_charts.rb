require 'optparse'
require 'fileutils'
require 'bigdecimal'
require 'bigdecimal/util'
require 'matplotlib/pyplot'
require 'numpy'
require 'pry'
require 'terminal-table'
require_relative 'get_keys'

class Stats
  attr_accessor :pareto, :size, :total, :percentages, :nodes, :stddevs

  def initialize
    @size = 0
    @pareto = []
    @percentages = {}
    @total = []
    @nodes = []
    @stddevs = {}
  end
end

def extract_data(size, length)
  stats = Stats.new
  stats.size = size
  filename = if length.nil?
               "#{get_keys}/amount_ruby_#{size}.txt"
             else
               "#{get_keys}/amount_ruby_#{size}_#{length}.txt"
             end
  lines_list = File.readlines(filename)

  total_values = []
  total_std = nil

  lines_list.each_with_index do |line|
    line = line.split

    case line[0]
    when "NODES"
      stats.nodes << line[1].to_f
    when 'PER'
      key = line[1]
      value = line[2].to_f
      std = line[4].to_f

      stats.percentages[key] ||= []
      stats.stddevs[key] ||= []

      stats.percentages[key] << value
      stats.stddevs[key] << std
    when 'TOTAL'
      total = line[1].to_f
      total_std = line[3].to_f
      stats.total << total

      stats.percentages.each do |k, v|
        idx = v.size - 1
        next if idx.negative?

        value = v[idx]
        std = stats.stddevs[k][idx]

        # Calcular o valor percentual
        value_percent = (value * 100.0) / total

        # Propagação de incerteza
        rel_std_value = std / value
        rel_std_total = total_std / total
        combined_rel_error = Math.sqrt(rel_std_value**2 + rel_std_total**2)
        std_percent = value_percent * combined_rel_error

        stats.percentages[k][idx] = value_percent
        stats.stddevs[k][idx] = std_percent
      end
    end
  end

  stats
end

def sanitize_stats(stats)
  stats.nodes.each_with_index do |node, i|
    if node < 2 || stats.total[i].zero?
      stats.percentages.each { |k, v| v[i] = nil }
      stats.stddevs.each { |k, v| v[i] = nil }
      stats.total[i] = nil
      stats.nodes[i] = nil
    end
  end
end

def save_charts(stats, length)
  plt = Matplotlib::Pyplot

  _, ax = plt.subplots
  ax.set_xlabel('Nível (n° médio de nós)')
  ax.set_ylabel('Convergência (%)')

  sanitize_stats(stats)

  x1 = Numpy.arange(1, stats.percentages.first.last.compact.size + 1)
  y1 = stats.percentages.first.last.compact

  rows = []

  stats.percentages.each do |k, array|
    array = array.compact
    stddev = stats.stddevs[k].compact

    x = Numpy.arange(1, array.size + 1)
    y = Numpy.array(array)

    # DESCOMENTAR PARA GERAR GRÁFICO COM BARRA DE ERRO:
    # yerr = Numpy.array(stddev)
    # ax.errorbar(x, y, yerr: yerr, label: "#{k}", fmt: 'o-', capsize: 3)

    ax.plot(x, y, label: "#{k}", marker: '.' )

    # DESCOMENTAR PARA GERAR A TABELA:
    array.each_with_index do |val, i|
      rows << ["#{k}", "Nível #{i + 1}", "#{val.round(2)} ± #{stddev[i].round(2)}"]
    end
    rows << ["-", "-", "-"]
  end

  next_number = ((y1.min / 10.0).ceil) * 10

  # min_number = if y1.min > 50
  #   50
  # else
  #   45
  # end

  ax.legend(loc: 'upper center', bbox_to_anchor: [0.5, -0.3], fancybox: false, shadow: false, ncols: 3)
  ax.set_xlim(1, x1.size)
  ax.set_ylim(y1.min - 5, 100)
  ax.set_xmargin(0)
  ax.set_ymargin(0)

  plt.grid(axis: 'both')

  plt.xticks(
    Numpy.arange(1, x1.size + 1), (1...(x1.size + 1)).map { |i| "#{i} (#{stats.nodes[i-1]&.round(1)})" },
    rotation: 45
  )
  plt.yticks((next_number-10..100).step(10).to_a)

  name = if length.nil?
    "#{get_keys}/metrics_amount_ruby_#{stats.size}_#{get_keys}.pdf"
  else
    "#{get_keys}/metrics_amount_ruby_#{stats.size}_#{get_keys}_#{length}.pdf"
  end

  plt.savefig(name, format: 'pdf', dpi: 120, bbox_inches: 'tight')
  plt.close

  # Gerar tabela resumo como PDF (usando Terminal::Table)
  table = Terminal::Table.new(
    title: "Resumo do Gráfico - Tamanho #{stats.size}",
    headings: ['Top X', 'Nível', 'Convergência ± Desvio'],
    rows: rows
  )

  File.open("#{get_keys}/resume_plot_#{stats.size}.txt", "w") do |f|
    f.puts table
  end
end

def save_teste(stats)
  plt = Matplotlib::Pyplot
  _, ax = plt.subplots
  ax.set_xlabel('nível')
  ax.set_ylabel('quantidade')

  name = "#{get_keys}/network_distribution_#{stats.size}_#{get_keys}.pdf"

  plt.grid(axis: 'both')
  ax.plot((1..stats.total.size).to_a, stats.total, label: "Caminhos", marker: '.' )
  ax.plot((1..stats.nodes.size).to_a, stats.nodes, label: "Nós", marker: '.' )
  ax.legend(loc: 'upper center', bbox_to_anchor: [0.5, -0.15], fancybox: false, shadow: false, ncols: 3)

  plt.savefig(name, format: 'pdf', dpi: 120, bbox_inches: 'tight')
  plt.close
end

def plot_percentages_regression(stats, start_level, end_level)
  plt = Matplotlib::Pyplot
  _, ax = plt.subplots
  ax.set_xlabel('Nível')
  ax.set_ylabel('Convergência (%)')

  FileUtils.mkdir_p "#{get_keys}/lin_regression/#{stats.size}"

  name = "#{get_keys}/lin_regression/#{stats.size}/lin_regression_#{start_level}-#{end_level}_#{stats.size}_#{get_keys}.pdf"

  ax.set_ylim(0, 100)

  ticker = Matplotlib::Pyplot.matplotlib[:ticker]
  ax.xaxis.set_major_locator(ticker[:MaxNLocator].new(integer: true))

  stats.percentages.each do |key, values|
    next unless key == "5"

    levels = (1..values.size).to_a[start_level-1..end_level-1]
    percentages = values[start_level-1..end_level-1]

    next if levels.nil? || percentages.nil? || levels.empty? || percentages.empty?

    x = Numpy.array(levels)
    y = Numpy.array(percentages)
    coef = Numpy.polyfit(x, y, 1)
    yerr = Numpy.array(stats.stddevs[key][start_level-1..end_level-1].compact)
    fit_line = coef[0] * x + coef[1]

    ax.errorbar(x, y, yerr: yerr, label: "Data", fmt: 'o-', capsize: 3)

    ax.plot(levels, percentages, marker: '.', linestyle: '', label: 'Data')
    ax.plot(levels, fit_line, color: 'red', linestyle: '-', label: 'Trend')

    equation = sprintf("y = %.2fx + %.2f", coef[0], coef[1])
    ax.set_title("#{equation}")
  end

  ax.legend(loc: 'upper right')

  plt.savefig(name, format: 'pdf', dpi: 120, bbox_inches: 'tight')
  plt.close
end

def print_table(stats)
  rows = []
  stats.percentages.each_with_index do |hash, i|
    rows << ["#{hash[0]}"] +
      hash[1].each_with_index.map do |e, j|
        "#{((e/100.0) * stats.total[j]).round(2)} (#{e.round(2)}%)"
      end
  end

  aux = stats.total.each_with_index.map do |total, i|
    "Nível: #{i+1}\n(Nós: #{stats.nodes[i].round(2)}, Caminhos: #{total.round(2)})"
  end

  table = Terminal::Table.new(
    title: "Percentagens em Relação ao TOTAL",
    headings: ['%'] + aux + ['Total'],
    rows: rows
  )

  File.open("#{get_keys}/percentages_table_#{stats.size}.txt", "w") do |file|
    file.puts table
  end
end

if __FILE__ == $PROGRAM_NAME
  options = {}
  OptionParser.new do |opts|
    opts.banner = 'Usage: example.rb [options]'

    opts.on('-lLENGTH', '--length_filter=LENGTH', 'Length Filter') do |v|
      options[:length_filter] = v.to_i
    end

    opts.on('-nNETWORK', '--network_filter=NETWORK', 'Network Filter') do |v|
      options[:network_filter] = v
    end

    opts.on('-startSTART', '--start_level=START', 'Start regression filter') do |v|
      options[:start_level] = v.to_i
    end

    opts.on('-endEND', '--end_level=END', 'End regression filter') do |v|
      options[:end_level] = v.to_i
    end

    opts.on('-t', '--table', 'Prints table') do |v|
      options[:table] = v
    end
  end.parse!

  sizes = if options[:network_filter].nil?
            Dir.entries(get_keys).select { |f| File.directory?(File.join(get_keys, f)) && !File.basename(f).start_with?('.') }
          else
            [options[:network_filter].to_s]
          end

  sizes.each do |size|
    puts "Computing data for network size: #{size}"
    stats = extract_data(size, options[:length_filter])

    if options[:table]
      print_table(stats)
    elsif options[:start_level]
      plot_percentages_regression(stats, options[:start_level], options[:end_level])
    else
      print_table(stats)
      save_charts(stats, options[:length_filter])
    end
  end
end
