require 'fileutils'
require 'optparse'

class Sim
  attr_accessor :pareto1, :pareto2, :m1, :m20, :m40, :m60, :m80, :m100, :total

  def initialize
    @pareto1 = []
    @pareto2 = []
    @m1 = []
    @m20 = []
    @m40 = []
    @m60 = []
    @m80 = []
    @m100 = []
    @total = []
  end
end

# read files and store the data
def extract_data(folder)
  # arrumar para fazer a média
  dir_list = Dir.glob("./#{get_keys}/#{folder}/**/").reject { |f| f == "./#{get_keys}/#{folder}/" }

  sim_list = []
  dir_list.each do |dir|
    sim = Sim.new
    input_file = File.open("#{dir}/new_output6.txt", "r")
    lines_list = input_file.readlines

    lines_list.each_with_index do |line|
      line = line.split

      case line[0]
      when "PAR"
        sim.pareto1 << line[1].to_f
        sim.pareto2 << line[2].to_f
      when "TOTAL"
        sim.total << line[1].to_f
      when "PER"
        case line[1]
        when '1'
          sim.m1 << line[2].to_f
        when '20'
          sim.m20 << line[2].to_f
        when '40'
          sim.m40 << line[2].to_f
        when '60'
          sim.m60 << line[2].to_f
        when '80'
          sim.m80 << line[2].to_f
        when '100'
          sim.m100 << line[2].to_f
        end
      end

      sim_list << sim
    end
  end

  sim_list
end

# max num of hops in all files
def calc_max_sim_size(sim_list)
  sim_list.map { |sim| sim.m1.size }.max
end

# calc mean
def calc_mean(sim_list, max_sim_size, length_filter)
  sims_mean = Sim.new
  sim_amount = sim_list.size

  max_sim_size.times do |i|
    _sim_in_hop_counter = 0
    sims_mean.pareto1[i] = 0
    sims_mean.pareto2[i] = 0
    sims_mean.m1[i] = 0
    sims_mean.m20[i] = 0
    sims_mean.m40[i] = 0
    sims_mean.m60[i] = 0
    sims_mean.m80[i] = 0
    sims_mean.m100[i] = 0
    sims_mean.total[i] = 0

    sim_list.each do |sim|
      sim_size = sim.m1.size
      next if length_filter && max_sim_size != sim_size

      if i < sim_size
        sims_mean.pareto1[i] += sim.pareto1[i]
        sims_mean.pareto2[i] += sim.pareto2[i]
        sims_mean.m1[i] += sim.m1[i]
        sims_mean.m20[i] += sim.m20[i]
        sims_mean.m40[i] += sim.m40[i]
        sims_mean.m60[i] += sim.m60[i]
        sims_mean.m80[i] += sim.m80[i]
        sims_mean.m100[i] += sim.m100[i]
        sims_mean.total[i] += sim.total[i]
      end
    end

    sims_mean.pareto1[i] /= sim_amount.to_f
    sims_mean.pareto2[i] /= sim_amount.to_f
    sims_mean.m1[i] /= sim_amount.to_f
    sims_mean.m20[i] /= sim_amount.to_f
    sims_mean.m40[i] /= sim_amount.to_f
    sims_mean.m60[i] /= sim_amount.to_f
    sims_mean.m80[i] /= sim_amount.to_f
    sims_mean.m100[i] /= sim_amount.to_f
    sims_mean.total[i] /= sim_amount.to_f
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
      f.puts "hop: #{i + 1}"
      f.puts "PAR1 #{sims_mean.pareto1[i]}"
      f.puts "PAR2 #{sims_mean.pareto2[i]}"
      f.puts "P1 #{sims_mean.m1[i]}"
      f.puts "P20 #{sims_mean.m20[i]}"
      f.puts "P40 #{sims_mean.m40[i]}"
      f.puts "P60 #{sims_mean.m60[i]}"
      f.puts "P80 #{sims_mean.m80[i]}"
      f.puts "P100 #{sims_mean.m100[i]}"
      f.puts "TOTAL #{sims_mean.total[i]}"
    end
  end
end

def get_keys
  "1"
end

if __FILE__ == $PROGRAM_NAME
  options = {}
  OptionParser.new do |opts|
    opts.banner = "Usage: example.rb [options]"

    opts.on("-l", "--length_filter LENGTH", Integer, "Length filter") do |v|
      options[:length_filter] = v
    end

    opts.on("-n", "--network_filter NETWORK", Integer, "Network filter") do |v|
      options[:network_filter] = v
    end
  end.parse!

  sizes = if options[:network_filter].nil?
            Dir.entries(get_keys).select { |f| File.directory?(File.join(get_keys, f)) && !['.', '..'].include?(f) }
          else
            [options[:network_filter].to_s]
          end

  sizes.each do |size|
    puts "Computing data for network size: #{size}"
    sim_list = extract_data(size)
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
