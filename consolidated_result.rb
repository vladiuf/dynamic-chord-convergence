def load_nodes_and_visits(file_path)
  nodes = {}
  current_hop = nil

  File.foreach(file_path) do |line|
    if line.start_with?("HOP:")
      current_hop = line.strip.split[1].to_i
    elsif line.start_with?("END_HOP")
      current_hop = nil
    elsif line.start_with?("NODE")
      node_id, count = line.strip.split[1..2]
      count = count.to_i

      nodes[node_id] ||= []

      nodes[node_id] << { hop: current_hop, visits: count }
    end
  end

  nodes
end

def node_origin(node_id, nodes_original, nodes_dynamic)
  if nodes_original.key?(node_id)
    "Original"
  elsif nodes_dynamic.key?(node_id)
    "Adição"
  else
    "Desconhecido"
  end
end

if ARGV.length != 2
  puts "Uso: ruby script.rb <tamanho_original> <tamanho_alterado>"
  exit
end

size_original = ARGV[0]
size_dynamic = ARGV[1]

output_file = "consolidated_#{size_original}_#{size_dynamic}_increase_output.txt"

nodes_original = load_nodes_and_visits("1/#{size_original}/1234567890/output2.txt")
nodes_dynamic = load_nodes_and_visits("1/#{size_dynamic}/1234567890/output2.txt")

visits_by_hop = Hash.new { |hash, key| hash[key] = [] }

nodes_dynamic.each do |node_id, visits|
  visits.each do |visit|
    hop = visit[:hop]
    visits_in_original = nodes_original[node_id]&.find { |h| h[:hop] == hop }&.fetch(:visits, 0) || 0
    diff = visit[:visits] - visits_in_original

    visits_by_hop[hop] << { node_id: node_id, diff: diff, original_visits: visits_in_original, new_visits: visit[:visits] }
  end
end

File.open(output_file, 'w') do |file|
  visits_by_hop.each do |hop, visits|
    top_increases = visits.sort_by { |v| -v[:diff] }.first(5)

    file.puts "\nHOP #{hop}:"
    top_increases.each_with_index do |node, index|
      node_id = node[:node_id]
      diff = node[:diff]
      origin = node_origin(node_id, nodes_original, nodes_dynamic)

      file.puts "  #{index + 1}. NODE #{node_id}:"
      file.puts "    Aumento: #{diff}"
      file.puts "    Visitas Original: #{node[:original_visits]}"
      file.puts "    Visitas Novo: #{node[:new_visits]}"
      file.puts "    Origem: #{origin}"
    end
  end

  file.puts "\nCount Original: #{nodes_original.count}"
  file.puts "Count Add: #{nodes_dynamic.count}"
end

puts "Resultado salvo em #{output_file}"
