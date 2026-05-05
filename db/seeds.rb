puts "Criando usuario admin..."

admin = User.find_or_create_by!(email: "admin@example.com") do |u|
  u.password = "password123"
  u.password_confirmation = "password123"
end
admin.create_profile!(role: :admin, name: "Admin") unless admin.profile

puts "Admin criado: #{admin.email}"
puts "Seed concluido."

puts "Criando configuracao do ClockJob..."

JobConfig.find_or_create_by!(name: "ClockJob") do |jc|
  jc.display_name = "Relogio (Demo)"
  jc.max_monthly_executions = nil
  jc.timeout_seconds = 60
  jc.max_retries = 0
  jc.active = true
end

puts "ClockJob configurado."
