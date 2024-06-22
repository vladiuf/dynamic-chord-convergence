def get_keys
  keys = File.read("keys.cfg").rstrip
  if @first_time
    puts "number of keys: #{keys}"
  end
  @first_time = false
  keys
end

@first_time = true
get_keys()
