require 'fileutils'
require 'optparse'
require_relative 'get_keys'
require 'pry'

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
    # input_file = File.open("#{dir}/new_output6.txt", "r")
    input_file = File.open("#{dir}/generated_output6.txt", "r")
    lines_list = input_file.readlines

    lines_list.each_with_index do |line|
      line = line.split

      case line[0]
      # when "PAR"
      #   sim.pareto1 << line[1].to_f
      #   sim.pareto2 << line[2].to_f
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

def calc_std_dev(sim_list, sims_mean, max_sim_size, length_filter)
  sims_std_dev = Sim.new
  sim_amount = sim_list.size

  # Inicializa estruturas para armazenar desvios
  sim_list.first.percentages.each do |k, _|
    sims_std_dev.percentages[k] = []
  end

  max_sim_size.times do |i|
    sims_std_dev.total[i] = 0.0
    sims_std_dev.nodes[i] = 0.0

    sim_list.each do |sim|
      next if length_filter && max_sim_size != sim.percentages.first.last.size
      next unless i < sim.percentages.first.last.size

      # Calcula a soma dos quadrados das diferenças
      sims_std_dev.total[i] += (sim.total[i] - sims_mean.total[i]) ** 2
      sims_std_dev.nodes[i] += (sim.nodes[i] - sims_mean.nodes[i]) ** 2

      sim.percentages.each do |k, array|
        sims_std_dev.percentages[k][i] ||= 0.0
        sims_std_dev.percentages[k][i] += (sim.percentages[k][i] - sims_mean.percentages[k][i]) ** 2
      end
    end

    # Divide pela quantidade de simulações e tira a raiz quadrada
    sims_std_dev.total[i] = Math.sqrt(sims_std_dev.total[i] / sim_amount)
    sims_std_dev.nodes[i] = Math.sqrt(sims_std_dev.nodes[i] / sim_amount)

    sims_std_dev.percentages.each do |k, _|
      sims_std_dev.percentages[k][i] = Math.sqrt(sims_std_dev.percentages[k][i] / sim_amount)
    end
  end

  sims_std_dev
end

# max num of hops in all files
def calc_max_sim_size(sim_list)
  sim_list.map do |sim|
    next unless sim.percentages.first

    sim.percentages.first.last.size
  end.compact.max
end

# calc mean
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

# save mean and std_dev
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

      max_sim_size = calc_max_sim_size(sim_list)
      mean = calc_mean(sim_list, max_sim_size, false)
      std_dev = calc_std_dev(sim_list, mean, max_sim_size, false)
      save_data(size, mean, std_dev, max_sim_size, false)
    else
      begin
        mean = calc_mean(sim_list, options[:length_filter], true)
        std_dev = calc_std_dev(sim_list, mean, options[:length_filter], true)
        save_data(size, mean, std_dev, options[:length_filter], true)
      rescue ZeroDivisionError
        abort("This network size has no simulations with this amount of hops. Aborting.")
      end
    end
  end
end
