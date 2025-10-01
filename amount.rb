require 'fileutils'
require 'optparse'
require_relative 'get_keys'
require 'pry'
require 'matplotlib/pyplot'
require 'numpy'

class Sim
  attr_accessor :pareto1, :pareto2, :percentages, :total, :nodes

  def initialize
    @pareto1 = []
    @pareto2 = []
    @percentages = {}
    @total = []
    @nodes = []
  end
end

# read files and store the data
def extract_data(folder, seed_filter)
  dir_list = Dir.glob("./#{get_keys}/#{folder}/#{(seed_filter == 'all' ? '**' : seed_filter)}/").reject do |f|
    f == "./#{get_keys}/#{folder}/" || f.include?('/analysis/')
  end

  sim_list = []
  dir_list.each do |dir|
    sim = Sim.new
    input_file = File.open("#{dir}/generated_output6.txt", "r")
    lines_list = input_file.readlines

    lines_list.each_with_index do |line|
      line = line.split

      case line[0]
      when "TOTAL"
        sim.total << line[1].to_f
      when "NODES"
        sim.nodes << line[1].to_f
      when "PER"
        sim.percentages[line[1]] ||= []
        sim.percentages[line[1]] << line[2].to_f
      end
    end

    sim_list << sim
  rescue => e
    puts e.message
  end

  sim_list
end

def integer_data?(arr)
  return false if arr.empty?
  arr.all? { |v| v.is_a?(Integer) || (v.is_a?(Float) && (v % 1).zero?) } && arr.min >= 0
end

def proportion_data?(arr)
  return false if arr.empty?
  arr.all? { |v| v.is_a?(Numeric) && v >= 0.0 && v <= 1.0 }
end

def log_factorial(k)
  Math.lgamma(k + 1).first
end

def binom_logpmf(k, n, p)
  return -Float::INFINITY if p <= 0.0 || p >= 1.0 || n < k || n <= 0
  log_c = log_factorial(n) - log_factorial(k) - log_factorial(n - k)
  log_c + k * Math.log(p) + (n - k) * Math.log(1 - p)
end

def poisson_logpmf(k, lambda_)
  return -Float::INFINITY if lambda_ <= 0 || k < 0
  k * Math.log(lambda_) - lambda_ - log_factorial(k)
end

def fit_poisson_counts(values)
  lambda_hat = values.sum.to_f / values.size
  ll = values.sum { |k| poisson_logpmf(k.to_i, lambda_hat) }
  aic = 2 * 1 - 2 * ll # k=1
  { model: :poisson, mu: lambda_hat, sigma: Math.sqrt(lambda_hat), aic: aic }
end

def fit_binomial_counts(values, n_max_multiplier: 3, n_cap: 1000)
  max_k = values.max.to_i
  return nil if max_k <= 0
  n_min = [max_k, 1].max
  n_max = [max_k * n_max_multiplier, n_cap].max
  mean = values.sum.to_f / values.size

  best = nil
  (n_min..n_max).each do |n|
    p_hat = mean / n.to_f
    next if p_hat <= 0.0 || p_hat >= 1.0
    ll = values.sum { |k| binom_logpmf(k.to_i, n, p_hat) }
    aic = 2 * 2 - 2 * ll # k=2 (n,p)
    sigma = Math.sqrt(n * p_hat * (1 - p_hat))
    cand = { model: :binomial_counts, n: n, p: p_hat, mu: n * p_hat, sigma: sigma, aic: aic }
    best = cand if best.nil? || cand[:aic] < best[:aic]
  end
  best
end

def fit_binomial_proportions(values)
  mean = values.sum.to_f / values.size
  var = values.map { |v| (v - mean) ** 2 }.sum / values.size.to_f
  return nil if var <= 0.0 || mean <= 0.0 || mean >= 1.0
  n_hat = (mean * (1 - mean) / var)
  return nil if n_hat.nan? || n_hat.infinite? || n_hat < 1.0
  n_hat = n_hat.round
  p_hat = mean
  mu = p_hat
  sigma = Math.sqrt(p_hat * (1 - p_hat) / n_hat)
  xs = values.map { |y| [[(y * n_hat).round, 0].max, n_hat].min }
  ll = xs.sum { |k| binom_logpmf(k, n_hat, p_hat) }
  aic = 2 * 2 - 2 * ll
  { model: :binomial_proportions, n: n_hat, p: p_hat, mu: mu, sigma: sigma, aic: aic }
end

def infer_moments(values, empirical = false)
  mean_emp = values.sum.to_f / values.size
  var_emp  = values.map { |v| (v - mean_emp)**2 }.sum / values.size.to_f
  best = { model: :empirical, mu: mean_emp, sigma: Math.sqrt([var_emp, 0.0].max), aic: Float::INFINITY }

  if empirical
    return best
  end

  # Sempre retornar poisson:
  # fit_poisson_counts(values)

  if integer_data?(values)
    pois = fit_poisson_counts(values)
    bino = fit_binomial_counts(values)
    [pois, bino, best].compact.min_by { |m| m[:aic] }
  elsif proportion_data?(values)
    bino_prop = fit_binomial_proportions(values)
    [bino_prop, best].compact.min_by { |m| m[:aic] }
  else
    best
  end
rescue
  { model: :empirical, mu: mean_emp, sigma: Math.sqrt([var_emp, 0.0].max), aic: Float::INFINITY }
end

def plot_distributions(sim_list, key, size, empirical)
  length = sim_list.first.percentages[key].size

  puts "Generating Distributions..."

  length.times do |i|
    values = sim_list.map { |s| s.percentages[key][i] }.compact
    totals = sim_list.map { |s| s.total[i] }.compact
    ## binding.pry
    # level_values = sim_list.map { |s| s.percentages[key][i] }.compact
    # totals = sim_list.map { |s| s.total[i] }.compact

    # values = level_values.each_with_index.map do |v, i|
    #   level_values[i] / totals[i]
    # end

    next if values.empty? && totals.empty?

    [{ values: values, type: :percentages }, { values: totals, type: :totals }].each do |hash|
      values = hash[:values]
      type = hash[:type]

      fit = infer_moments(values, empirical)
      mu = fit[:mu]
      sigma = fit[:sigma]
      label = case fit[:model]
              when :binomial_counts
                "Binomial(n=#{fit[:n]}, p=#{fit[:p].round(3)})"
              when :binomial_proportions
                "Binomial P.(n≈#{fit[:n]}, p≈#{fit[:p].round(3)})"
              when :poisson
                "Poisson(λ=#{fit[:mu].round(3)})"
              else
                "Empírica"
              end

      # x = Numpy.linspace(values.min, values.max, 100)
      # y = if sigma.nil? || sigma <= 0
      #       Numpy.zeros_like(x)
      #     else
      #       (1 / (sigma * Math.sqrt(2 * Math::PI))) * Numpy.exp(-((x - mu)**2) / (2 * sigma**2))
      #     end

      plt = Matplotlib::Pyplot
      plt.figure
      plt.hist(values, bins: 10, density: false, alpha: 0.6, color: 'gray')
      plt.title("Nível #{i+1} #{type == :totals ? '(Total)' : ''} — #{label} (#{mu.round(3)}±#{sigma.round(3)})")
      plt.xlabel("Caminhos")
      plt.ylabel("Ocorrências")
      plt.savefig("#{get_keys}/dist_#{size}_#{key}_#{i+1}_#{type.to_s}.png")
      plt.close
    end
  end
end

def plot_all_distributions(sim_list, size, empirical: false)
  sim_list.first.percentages.keys.each do |key|
    plot_distributions(sim_list, key, size, empirical)
  end
end

def calc_max_sim_size(sim_list)
  sim_list.map do |sim|
    next unless sim.percentages.first
    sim.percentages.first.last.size
  end.compact.max
end

def infer_all_means_and_stds(sim_list, max_sim_size)
  sims_mean = Sim.new
  sims_std_dev = Sim.new

  sim_list.first.percentages.each_key do |k|
    sims_mean.percentages[k] = []
    sims_std_dev.percentages[k] = []
  end

  max_sim_size.times do |i|
    # Percentuais
    sim_list.first.percentages.each_key do |k|
      values = sim_list.map { |s| s.percentages[k][i] }.compact
      if values.empty?
        sims_mean.percentages[k][i] = nil
        sims_std_dev.percentages[k][i] = nil
      else
        fit = infer_moments(values)
        sims_mean.percentages[k][i] = fit[:mu]
        sims_std_dev.percentages[k][i] = fit[:sigma]
      end
    end

    # NODES
    node_values = sim_list.map { |s| s.nodes[i] }.compact
    unless node_values.empty?
      fit_nodes = infer_moments(node_values)
      sims_mean.nodes[i] = fit_nodes[:mu]
      sims_std_dev.nodes[i] = fit_nodes[:sigma]
    end

    # TOTAL
    total_values = sim_list.map { |s| s.total[i] }.compact
    unless total_values.empty?
      fit_total = infer_moments(total_values)
      sims_mean.total[i] = fit_total[:mu]
      sims_std_dev.total[i] = fit_total[:sigma]
    end
  end

  [sims_mean, sims_std_dev]
end

def calc_mean(sim_list, max_sim_size, length_filter)
  sims_mean = Sim.new
  sim_amount = sim_list.size

  sim_list.first.percentages.each do |k, _|
    sims_mean.percentages[k] = []
  end

  max_sim_size.times do |i|
    sims_mean.total[i] = 0.0
    sims_mean.nodes[i] = 0.0

    sim_list.each do |sim|
      next if length_filter && max_sim_size != sim.percentages.first.last.size
      next unless sim.percentages.first
      next unless i < sim.percentages.first.last.size

      sim.percentages.each do |k, array|
        sims_mean.percentages[k][i] ||= 0.0
        sims_mean.percentages[k][i] += sim.percentages[k][i]
      end

      sims_mean.total[i] += sim.total[i]
      sims_mean.nodes[i] += sim.nodes[i]
    end

    sims_mean.percentages.each do |k, _|
      sims_mean.percentages[k][i] /= sim_amount.to_f
    end

    sims_mean.total[i] /= sim_amount.to_f
    sims_mean.nodes[i] /= sim_amount.to_f
  end

  sims_mean
end

def calc_std_dev(sim_list, sims_mean, max_sim_size, length_filter)
  sims_std_dev = Sim.new
  sim_amount = sim_list.size

  sim_list.first.percentages.each do |k, _|
    sims_std_dev.percentages[k] = []
  end

  max_sim_size.times do |i|
    sims_std_dev.total[i] = 0.0
    sims_std_dev.nodes[i] = 0.0

    sim_list.each do |sim|
      next if length_filter && max_sim_size != sim.percentages.first.last.size
      next unless i < sim.percentages.first.last.size

      sims_std_dev.total[i] += (sim.total[i] - sims_mean.total[i]) ** 2
      sims_std_dev.nodes[i] += (sim.nodes[i] - sims_mean.nodes[i]) ** 2

      sim.percentages.each do |k, array|
        sims_std_dev.percentages[k][i] ||= 0.0
        sims_std_dev.percentages[k][i] += (sim.percentages[k][i] - sims_mean.percentages[k][i]) ** 2
      end
    end

    sims_std_dev.total[i] = Math.sqrt(sims_std_dev.total[i] / sim_amount)
    sims_std_dev.nodes[i] = Math.sqrt(sims_std_dev.nodes[i] / sim_amount)

    sims_std_dev.percentages.each do |k, _|
      sims_std_dev.percentages[k][i] = Math.sqrt(sims_std_dev.percentages[k][i] / sim_amount)
    end
  end

  sims_std_dev
end

def save_data(size, sims_mean, sims_std_dev, max_sim_size, is_filtered)
  filename = if is_filtered
               "#{get_keys}/amount_ruby_#{size}_#{max_sim_size}.txt"
             else
               "#{get_keys}/amount_ruby_#{size}.txt"
             end

  File.open(filename, "w") do |f|
    max_sim_size.times do |i|
      sims_mean.percentages.each do |k, array|
        f.puts "PER #{k} #{array[i]} ± #{sims_std_dev.percentages[k][i]}"
      end
      f.puts "NODES #{sims_mean.nodes[i]} ± #{sims_std_dev.nodes[i]}"
      f.puts "TOTAL #{sims_mean.total[i]} ± #{sims_std_dev.total[i]}"
      f.puts
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  options = {}
  OptionParser.new do |opts|
    opts.banner = "Usage: example.rb [options]"

    opts.on('-lLENGTH', '--length_filter=LENGTH', 'Length Filter') do |v|
      options[:length_filter] = v.to_i
    end

    opts.on('-nNETWORK', '--network_filter=NETWORK', 'Network Filter') do |v|
      options[:network_filter] = v.to_s
    end

    opts.on('-sSEED', '--seed_filter=SEED', 'Seed Filter') do |v|
      options[:seed_filter] = v.to_s
    end
  end.parse!

  sizes = if options[:network_filter].nil?
            Dir.entries(get_keys).select { |f| File.directory?(File.join(get_keys, f)) && !['.', '..'].include?(f) }
          else
            [options[:network_filter].to_s]
          end

  sizes.each do |size|
    puts "Computing data for network size: #{size}"
    sim_list = extract_data(size, options[:seed_filter])

    if options[:length_filter].nil?
      length_map = sim_list.each_with_object({}) do |sim, hash|
        hash[sim.percentages.first.last.size] ||= 0
        hash[sim.percentages.first.last.size] += 1
      end

      puts length_map

      length_filter = length_map.max_by { |_, v| v }.first
      sim_list = sim_list.filter { |sim| sim.percentages.first.last.size == length_filter }

      # max_sim_size = calc_max_sim_size(sim_list)

      # COM INFERÊNCIA:
      # plot_all_distributions(sim_list, size)
      plot_all_distributions(sim_list, size, empirical: false)
      mean, std_dev = infer_all_means_and_stds(sim_list, length_filter)

      # SEM INFERÊNCIA:
      # mean, std_dev = [calc_mean(sim_list, max_sim_size, length_filter), calc_std_dev(sim_list, mean, max_sim_size, length_filter)]

      save_data(size, mean, std_dev, length_filter, false)
    else
      # begin
      #   max_sim_size = options[:length_filter]

      #   # INFERÊNCIA:
      #   sims_mean, sims_std_dev = infer_all_means_and_stds(sim_list, max_sim_size)

      #   # ANTIGO:
      #   sims_mean = calc_mean(sim_list, max_sim_size, length_filter)
      #   sims_std_dev = calc_std_dev(sim_list, sims_mean, max_sim_size, length_filter)

      #   save_data(size, sims_mean, sims_std_dev, options[:length_filter], true, sim_list)
      # rescue ZeroDivisionError
      #   abort("This network size has no simulations with this amount of hops. Aborting.")
      # end
    end
  end
end
