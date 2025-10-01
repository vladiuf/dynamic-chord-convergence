require 'pycall/import'
require_relative 'get_keys'
require 'pry'
include PyCall::Import

pyimport 'matplotlib.pyplot', as: 'plt'

class Sim
  attr_accessor :percentages, :total, :nodes

  def initialize
    @percentages = {}
    @total = []
    @nodes = []
  end
end

# Lê os arquivos brutos (generated_output6.txt)
def extract_data(folder, seed_filter)
  dir_list = Dir.glob("./#{get_keys}/#{folder}/#{(seed_filter == 'all' ? '**' : seed_filter)}/").reject do |f|
    f == "./#{get_keys}/#{folder}/" || f.include?('/analysis/')
  end

  sim_list = []
  dir_list.each do |dir|
    sim = Sim.new
    input_file = File.open("#{dir}/generated_output6.txt", "r")
    lines_list = input_file.readlines

    lines_list.each do |line|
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
    puts "Erro lendo #{dir}: #{e.message}"
  end

  sim_list
end

# Gera boxplot diretamente dos valores brutos
def plot_boxplot(size, seed_filter = 'all', type = "PER", key = "5")
  sim_list = extract_data(size, seed_filter)
  return if sim_list.empty?

  # monta lista de listas para o boxplot
  values_per_hop = []

  max_len = sim_list.map { |s| s.total.size }.max

  max_len.times do |i|
    case type
    when "TOTAL"
      values = sim_list.map { |s| s.total[i] }.compact
    when "NODES"
      values = sim_list.map { |s| s.nodes[i] }.compact
    when "PER"
      values = sim_list.map { |s| s.percentages[key] && s.percentages[key][i] }.compact
    end

    values_per_hop << values unless values.empty?
  end

  return if values_per_hop.empty?

  fig, ax = plt.subplots
  ax.boxplot(values_per_hop, showfliers: true)
  ax.set_xlabel("Níveis (hops)")
  ax.set_ylabel("#{type} #{key}")
  ax.set_title("Boxplot bruto - #{type} #{key} - Tamanho #{size}")

  save_name = "#{get_keys}/boxplot_raw_#{type}_#{key}_#{size}.pdf"
  plt.savefig(save_name, format: 'pdf', dpi: 120, bbox_inches: 'tight')
  plt.close
  puts "Boxplot salvo em #{save_name}"
end

# --- MAIN ---
if __FILE__ == $PROGRAM_NAME
  size = 5000
  plot_boxplot(size, 'all', "PER", "5")
  plot_boxplot(size, 'all', "NODES")
  plot_boxplot(size, 'all', "TOTAL")
end
