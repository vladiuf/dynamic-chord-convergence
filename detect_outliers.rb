require 'set'

# Função para carregar os NODE_IDs de um arquivo
def load_nodes(file_path)
  nodes = Set.new
  File.foreach(file_path) do |line|
      next if line.start_with?("HOP:") || line.start_with?("END_HOP")
      node_id, _ = line.strip.split
      nodes.add(node_id)
  end
  nodes
end

# Função para carregar as visitas dos novos nós
def load_visits(file_path, new_nodes)
  visits = {}
  current_hop = nil
  File.foreach(file_path) do |line|
      if line.start_with?("HOP:")
          current_hop = line.strip.split[1].to_i
          visits[current_hop] = {}
      elsif line.start_with?("END_HOP")
          current_hop = nil
      elsif current_hop
          node_id, count = line.strip.split
          if new_nodes.include?(node_id)
              visits[current_hop][node_id] = count.to_i
          end
      end
  end
  visits
end

# Função para calcular a média e o desvio padrão
def calculate_stats(visit_counts)
  mean = visit_counts.sum / visit_counts.size.to_f
  variance = visit_counts.sum { |v| (v - mean) ** 2 } / visit_counts.size.to_f
  std_dev = Math.sqrt(variance)
  [mean, std_dev]
end

# Carregar os nós das duas simulações
nodes_500k = load_nodes("1/500000/1234567890/output2.txt")
nodes_600k = load_nodes("1/600000/1234567890/output2.txt")

# Identificar novos nós
new_nodes = nodes_600k - nodes_500k
puts "Total de novos nós adicionados: #{new_nodes.size}"

# Carregar as visitas dos novos nós
visits_600k = load_visits("1/600000/1234567890/output2.txt", new_nodes)

# Identificar outliers
outliers = {}
visits_600k.each do |hop, node_visits|
  visit_counts = node_visits.values
  mean, std_dev = calculate_stats(visit_counts)
  threshold = mean + 3 * std_dev  # Limiar para outliers
  node_visits.each do |node_id, count|
      if count > threshold
          outliers[node_id] = [hop, count]
      end
  end
end

# Exibir os outliers encontrados
puts "Outliers encontrados (NODE_ID, HOP, VISITAS):"
outliers.each do |node_id, (hop, count)|
  puts "#{node_id} #{hop} #{count}"
end
