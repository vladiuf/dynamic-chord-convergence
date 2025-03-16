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

def node_origin(node_id, nodes_500k, nodes_600k)
  if nodes_500k.key?(node_id)
    "Original (500k)"
  elsif nodes_600k.key?(node_id)
    "Adição (600k)"
  else
    "Desconhecido"
  end
end

def compare_visits(node_id, hop, nodes_500k, nodes_600k)
  visits_in_500k = nodes_500k[node_id]&.find { |h| h[:hop] == hop }&.fetch(:visits, 0) || 0
  visits_in_600k = nodes_600k[node_id]&.find { |h| h[:hop] == hop }&.fetch(:visits, 0) || 0

  if nodes_500k.key?(node_id)
    if visits_in_600k > visits_in_500k
      "Aumentou (#{visits_in_500k} -> #{visits_in_600k})"
    elsif visits_in_600k < visits_in_500k
      "Diminuiu (#{visits_in_500k} -> #{visits_in_600k})"
    else
      "Manteve (#{visits_in_500k})"
    end
  else
    "N/A (nó novo)"
  end
end

nodes_500k = load_nodes_and_visits("1/500000/1234567890/output2.txt")
nodes_600k = load_nodes_and_visits("1/600000/1234567890/output2.txt")

visits_by_hop = Hash.new { |hash, key| hash[key] = [] }

nodes_600k.each do |node_id, visits|
  visits.each do |visit|
    hop = visit[:hop]
    visits_by_hop[hop] << { node_id: node_id, visits: visit[:visits] }
  end
end

visits_by_hop.each do |hop, visits|
  top_nodes = visits.sort_by { |v| -v[:visits] }.first(5)

  puts "\nHOP #{hop}:"
  top_nodes.each_with_index do |node, index|
    node_id = node[:node_id]
    count = node[:visits]
    origin = node_origin(node_id, nodes_500k, nodes_600k)
    comparison = compare_visits(node_id, hop, nodes_500k, nodes_600k)
    puts "  #{index + 1}. NODE #{node_id}:"
    puts "    Visitas: #{count}"
    puts "    Origem: #{origin}"
    puts "    Comparação: #{comparison}"
  end
end

puts "\nCount Original: #{nodes_500k.count}"
puts "Count Add: #{nodes_600k.count}"
