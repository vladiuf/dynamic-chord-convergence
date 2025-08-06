require 'optparse'
require_relative 'get_keys'
require 'pry'

def generate_percentages(hops, input_file)
  start, finish, step = [3, 10, 1]

  percentage_ranges = (start..finish).step(step).to_a
  percentage_ranges << finish if percentage_ranges[-1] != finish

  hops = hops.map { |e| e - 1 }
  hops = hops.sort { |a, b| b <=> a }
  size_percentage = hops.size / 100.0

  input_file.write("TOTAL #{hops.sum}\n")
  input_file.write("NODES #{hops.size}\n")

  percentage_ranges.each do |percentage|
    nodes = hops.take((size_percentage * percentage).ceil)
    partial_sum = nodes.sum

    input_file.write("PER #{percentage} #{partial_sum} #{nodes.count}\n")
  end
end

def generate_fixed_amounts(hops, input_file)
  amounts = (1..10).to_a
  # amounts = [5]

  hops = hops.map { |e| e - 1 }
  hops = hops.sort { |a, b| b <=> a }

  input_file.write("TOTAL #{hops.sum}\n")
  input_file.write("NODES #{hops.size}\n")

  amounts.each do |amount|
    nodes = hops.take(amount)
    partial_sum = nodes.sum

    input_file.write("PER #{amount} #{partial_sum} #{nodes.count}\n")
  end
end

def input_data(size)
  dir_list = Dir.glob("./#{get_keys}/#{size}/**/").reject do |f|
    f == "./#{get_keys}/#{size}/" || f.include?('/analysis/')
  end

  puts "Generating input data for #{size} size network..."

  dir_list.each do |dir|
    read_file = File.open("#{dir}/output2.txt", "r")
    input_file = File.open("#{dir}/generated_output6.txt", "w")

    hops_aux = []

    read_file.readlines.each do |line|
      line = line.split

      if line[0] == 'NODE'
        hops_aux << (line[2] || line[1]).to_i
      elsif line[0] == 'END_HOP'
        # generate_percentages(hops_aux, input_file)
        generate_fixed_amounts(hops_aux, input_file)
        input_file.write("\n")
        hops_aux = []
      end
    end
  rescue => e
    puts e.message
  end
end

if __FILE__ == $PROGRAM_NAME
  options = {}
  OptionParser.new do |opts|
    opts.banner = 'Usage: example.rb [options]'

    opts.on('-nNETWORK', '--network_filter=NETWORK', 'Network Filter') do |v|
      options[:network_filter] = v.to_s
    end
  end.parse!

  sizes = if options[:network_filter].nil?
          Dir.entries(get_keys).select { |f| File.directory?(File.join(get_keys, f)) && !File.basename(f).start_with?('.') }
        else
          [options[:network_filter].to_s]
        end

  sizes.each do |size|
    input_data(size)
  end
end
