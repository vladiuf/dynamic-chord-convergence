require 'fileutils'
require 'optparse'
require_relative 'get_keys'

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

      sim_list << sim
    end
  rescue => e
    puts e.message
  end

  sim_list
end

# max num of hops in all files
def calc_max_sim_size(sim_list)
  sim_list.map { |sim| sim.percentages.first.last.size }.max
end

# calc mean
def calc_mean(sim_list, max_sim_size, length_filter)
  sims_mean = Sim.new
  sim_amount = sim_list.size

  sim_list.first.percentages.each do |k, _|
    sims_mean.percentages[k] = []
  end

  max_sim_size.times do |i|
    _sim_in_hop_counter = 0
    # sims_mean.pareto1[i] = 0
    # sims_mean.pareto2[i] = 0
    sims_mean.total[i] = 0
    sims_mean.nodes[i] = 0

    sim_list.each do |sim|
      sim_size = sim.percentages.first.last.size

      next if length_filter && max_sim_size != sim_size

      if i < sim_size
        # sims_mean.pareto1[i] += sim.pareto1[i]
        # sims_mean.pareto2[i] += sim.pareto2[i]

        sim.percentages.each do |k, array|
          sims_mean.percentages[k][i] ||= 0
          sims_mean.percentages[k][i] += sim.percentages[k][i]
        end

        sims_mean.total[i] += sim.total[i]
        sims_mean.nodes[i] += sim.nodes[i]
      end
    end

    # sims_mean.pareto1[i] /= sim_amount.to_f
    # sims_mean.pareto2[i] /= sim_amount.to_f

    sims_mean.percentages.each do |k, _|
      sims_mean.percentages[k][i] /= sim_amount.to_f
    end

    sims_mean.total[i] /= sim_amount.to_f
    sims_mean.nodes[i] /= sim_amount.to_f
  end

  sims_mean
end

# save mean and std_dev
def save_data(size, sims_mean, max_sim_size, is_filtered)
  filename = if is_filtered
               "#{get_keys}/amount_ruby_#{size}_#{max_sim_size}.txt"
             else
               "#{get_keys}/amount_ruby_#{size}.txt"
             end

  File.open(filename, "w") do |f|
    max_sim_size.times do |i|
      # f.puts "HOP: #{i + 1}"
      # f.puts "PAR1 #{sims_mean.pareto1[i]}"
      # f.puts "PAR2 #{sims_mean.pareto2[i]}"

      sims_mean.percentages.each do |k, array|
        f.puts "PER #{k} #{array[i]}"
      end
      f.puts "NODES #{sims_mean.nodes[i]}"
      f.puts "TOTAL #{sims_mean.total[i]}"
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
      max_sim_size = calc_max_sim_size(sim_list)
      mean = calc_mean(sim_list, max_sim_size, false)
      save_data(size, mean, max_sim_size, false)
    else
      begin
        mean = calc_mean(sim_list, options[:length_filter], true)
      rescue ZeroDivisionError
        abort("This network size has no simulations with this amount of hops. Aborting.")
      end
      save_data(size, mean, options[:length_filter], true)
    end
  end
end
