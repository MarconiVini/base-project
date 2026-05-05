namespace :db do
  desc "Reset completo do banco usando comandos rails db:*"
  task full_reset: :environment do
    abort("❌ NÃO RODE ISSO EM PRODUÇÃO") if Rails.env.production?

    puts "⚠️  Iniciando RESET COMPLETO do banco (#{Rails.env})"

    commands = [
      "bin/rails db:drop",
      "bin/rails db:schema:dump",
      "bin/rails db:create",
      "bin/rails db:migrate",
      "bin/rails db:seed",
      "bin/rails db:test:prepare",
      "bin/rails solid_queue:install",
      "bin/rails db:drop:queue",
      "bin/rails db:create:queue",
      "bin/rails db:schema:load:queue"
    ]

    commands.each do |cmd|
      puts "▶️  Executando: #{cmd}"
      success = system(cmd)

      unless success
        puts "❌ Falha ao executar: #{cmd}"
        exit(1)
      end
    end

    puts "✅ RESET COMPLETO FINALIZADO"
  end
end
