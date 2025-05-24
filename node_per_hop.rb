require 'fileutils'

def process_file(input_path, output_path)
  hops = {}
  current_hop = nil

  File.readlines(input_path).each do |line|
    line.strip!

    if line.start_with?("HOP:")
      current_hop = line.split.last.to_i
      hops[current_hop] = []
    elsif line.start_with?("NODE")
      _, node_id, paths = line.split
      hops[current_hop] << { node_id: node_id.to_i, paths: paths.to_i }
    elsif line.start_with?("END_HOP")
      current_hop = nil
    end
  end

  FileUtils.mkdir_p(File.dirname(output_path))

  File.open(output_path, 'w') do |file|
    hops.each do |hop_id, nodes|
      top_nodes = nodes.sort_by { |node| -node[:paths] }.first(10)

      file.puts "HOP #{hop_id}: TOP 10 NODES"
      top_nodes.each_with_index do |node, index|
        file.puts "  #{index + 1}. NODE #{node[:node_id]} com #{node[:paths]} caminhos"
      end
      file.puts ""
    end
  end
end

input_file = "1/600000/1234567890/output2.txt"
output_file = "#{input_file.match(/1\/(.*)\/output2.txt/)[1].split('/').join('_')}_output.txt"

process_file(input_file, output_file)
