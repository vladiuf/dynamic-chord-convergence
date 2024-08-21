# Recebe os argumentos
dynamic = ARGV[0].to_i
exp = ARGV[1].to_i
op = ARGV[2]
amount = ARGV[3].to_i

# Verifica se o arquivo existe
path = "example/test_#{exp}_nodes_30_exp.cfg"
unless File.exist?(path)
  puts "Erro: O arquivo '#{path}' não existe."
  exit 1
end

offset = (exp * (amount / 100.0)).to_i

if dynamic == 1
  lines = File.readlines(path).map do |line|
    if line.include?('add')
      op == 'add' ? "  add #{offset}\n" : "  add -#{offset}\n"
    elsif line.include?('minsize')
      "  minsize 1\n"
    elsif line.include?('maxsize')
      op == 'add' ? "  maxsize #{exp + offset + 1}\n" : "  maxsize #{exp}\n"
    elsif line.include?('path_append') && op == 'add'
      "  path_append #{offset}\n"
    else
      line
    end
  end
else
  lines = File.readlines(path).map do |line|
    if line.include?('add')
      "  add 0\n"
    elsif line.include?('minsize')
      "  minsize 2000000\n"
    elsif line.include?('maxsize')
      "  maxsize 0\n"
    elsif line.include?('path_append')
      "  path_append 0\n"
    else
      line
    end
  end
end

File.open(path, 'w') do |file|
  file.write(lines.join)
end
