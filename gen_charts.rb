require 'optparse'
require 'fileutils'
require 'bigdecimal'
require 'bigdecimal/util'
require 'matplotlib/pyplot'
require 'numpy'
require_relative 'get_keys'

class Stats
  attr_accessor :pareto, :p1, :p20, :p40, :p60, :p80, :p100, :size, :total

  def initialize
    @size = 0
    @pareto = []
    @p1 = []
    @p20 = []
    @p40 = []
    @p60 = []
    @p80 = []
    @p100 = []
    @total = []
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

  lines_list.each_with_index do |line|
    line = line = line.split
    # puts line.inspect

    amount = line[1].to_f

    case line[0]
    when "PAR1"
      stats.pareto << amount
    when "PAR2"
      stats.pareto[-1] *= 100 / amount
    when 'P1'
      stats.p1 << amount
    when 'P20'
      stats.p20 << amount
    when 'P40'
      stats.p40 << amount
    when 'P60'
      stats.p60 << amount
    when 'P80'
      stats.p80 << amount
    when 'P100'
      stats.p100 << amount
    when 'TOTAL'
      stats.p1[-1] *= 100 / amount
      stats.p20[-1] *= 100 / amount
      stats.p40[-1] *= 100 / amount
      stats.p60[-1] *= 100 / amount
      stats.p80[-1] *= 100 / amount
      stats.p100[-1] *= 100 / amount
      stats.total << amount
    end
  end

  stats
end

def save_charts(stats, length)
  x1 = Numpy.arange(1, stats.p1.size + 1)
  y1 = Numpy.array(stats.p1)
  x2 = Numpy.arange(1, stats.p20.size + 1)
  y2 = Numpy.array(stats.p20)
  x3 = Numpy.arange(1, stats.p40.size + 1)
  y3 = Numpy.array(stats.p40)
  x4 = Numpy.arange(1, stats.p60.size + 1)
  y4 = Numpy.array(stats.p60)
  x5 = Numpy.arange(1, stats.p80.size + 1)
  y5 = Numpy.array(stats.p80)
  x6 = Numpy.arange(1, stats.p100.size + 1)
  y6 = Numpy.array(stats.p100)

  plt = Matplotlib::Pyplot

  _, ax = plt.subplots
  ax.set_xlabel('nível (n° médio de nós)')
  ax.set_ylabel('%')

  ax.plot(x1, y1, label: '1%', marker: '.')
  ax.plot(x2, y2, label: '20%', marker: '.')
  ax.plot(x3, y3, label: '40%', marker: '.')
  ax.plot(x4, y4, label: '60%', marker: '.')
  ax.plot(x5, y5, label: '80%', marker: '.')
  ax.plot(x6, y6, label: '100%', marker: '.')

  # plt.legend(loc: 'upper left', bbox_to_anchor: [1, 1])
  next_number = ((y1.min / 10).ceil) * 10

  ax.legend(loc: 'upper center', bbox_to_anchor: [0.5, -0.3], fancybox: false, shadow: false, ncols: 6)
  ax.set_xlim(1, x1.size)
  ax.set_ylim(y1.min - 5, 100)

  ax.set_xmargin(0)
  ax.set_ymargin(0)

  plt.grid(axis: 'both')

  plt.xticks(Numpy.arange(1, x1.size + 1), (1...(x1.size + 1)).map { |i| "#{i}\n(#{stats.total[i-1].round(1)})" }, rotation: 45)
  plt.yticks((next_number-10..100).step(10).to_a)

  name = if length.nil?
           "#{get_keys}/metrics_amount_ruby_#{stats.size}_#{get_keys}"
         else
           "#{get_keys}/metrics_amount_ruby_#{stats.size}_#{get_keys}_#{length}"
         end

  plt.savefig(name, dpi: 120, bbox_inches: 'tight')
  plt.show
end

def save_pareto(stats, length)
  x1 = Numpy.arange(1, stats.pareto.size + 1)
  y1 = Numpy.array(stats.pareto)

  _, ax = Matplotlib::Pyplot.subplots
  ax.set_xlabel('nível')
  ax.set_ylabel('%')

  ax.plot(x1, y1, label: 'pareto (80% subcaminhos)', marker: '.')

  box = ax.get_position
  ax.set_position([box.x0, box.y0 + box.height * 0.15, box.width, box.height * 0.85])

  ax.legend(loc: 'upper center', bbox_to_anchor: [0.5, -0.15], fancybox: false, shadow: false, ncols: 1)
  ax.set_xlim(1, x1.size)
  ax.set_ylim(0, 100)

  ax.set_xmargin(0)
  ax.set_ymargin(0)

  Matplotlib::Pyplot.grid(axis: 'both')

  Matplotlib::Pyplot.xticks(Numpy.arange(1, x1.size + 1))
  Matplotlib::Pyplot.yticks(Numpy.arange(0, 101, 10))

  name = if length.nil?
           "#{get_keys}/pareto_#{stats.size}_#{get_keys}"
         else
           "#{get_keys}/pareto_#{stats.size}_#{get_keys}_#{length}"
         end

  Matplotlib::Pyplot.savefig(name, dpi: 100)
  Matplotlib::Pyplot.show
end

if __FILE__ == $PROGRAM_NAME
  options = {}
  OptionParser.new do |opts|
    opts.banner = 'Usage: example.rb [options]'

    opts.on('-lLENGTH', '--length_filter=LENGTH', 'Length Filter') do |v|
      options[:length_filter] = v.to_i
    end

    opts.on('-nNETWORK', '--network_filter=NETWORK', 'Network Filter') do |v|
      options[:network_filter] = v.to_i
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
    save_charts(stats, options[:length_filter])
    save_pareto(stats, options[:length_filter])
  end
end
