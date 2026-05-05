namespace :quality do
  desc "Executa testes, qualidade e segurança da aplicação"
  task check: :environment do
    puts "🧪 Rodando testes..."
    system("bin/rails test") || abort("❌ Testes falharam")

    puts "🧪 Rodando testes de sistema..."
    system("bin/rails test:system") || abort("❌ Testes falharam")

    puts "🔍 Rodando Brakeman..."
    system("bundle exec brakeman") || abort("❌ Brakeman falhou")

    puts "🎨 Rodando RuboCop..."
    system("bundle exec rubocop") || abort("❌ RuboCop falhou")

    puts "📦 Auditando Importmap..."
    system("bin/importmap audit") || abort("❌ Importmap audit falhou")

    puts "🔐 Rodando Bundler Audit..."
    system("bin/bundler-audit check --update") || abort("❌ Bundler Audit falhou")

    puts "✅ Tudo certo! Aplicação validada com sucesso."
  end
end
