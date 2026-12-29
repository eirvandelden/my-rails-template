# Configuration files

# Record which template version generated the app
template_version = File.read(File.expand_path("../VERSION", __dir__)).strip
environment %(config.x.template_version = "#{template_version}")
say "  ✓ Recorded template version #{template_version}", :green

# AGENTS.md is the app's own instructions for AI coding assistants; CLAUDE.md links to it relatively
create_file "AGENTS.md", <<~MARKDOWN, force: true
  # #{app_name}

  ## What this is

  Describe in one or two sentences what #{app_name} does and who uses it.

  ## Domain

  List the main nouns of #{app_name} (models, jobs, engines) and how they relate.

  ## Commands

  ```bash
  bin/setup
  bin/rails test
  bin/rubocop
  ```

  ## Gotchas

  Note anything an agent gets wrong here: conventions, traps, and files that are generated.
MARKDOWN
run "ln -sf AGENTS.md CLAUDE.md"
say "  ✓ Created AGENTS.md and linked CLAUDE.md to it", :green

# RuboCop rules come from the rubocop-eirvandelden gem; force replaces the file rails new generates
create_file ".rubocop.yml", <<~YAML, force: true
  inherit_gem:
    rubocop-eirvandelden:
      - config/default.yml
      - config/rails.yml
      - config/capybara.yml
YAML
say "  ✓ Created .rubocop.yml", :green

# Dependabot config; force replaces the file rails new generates, whose unindented sequences fail yamllint
create_file ".github/dependabot.yml", <<~YAML, force: true
  ---
  version: 2
  updates:
    - package-ecosystem: bundler
      directory: "/"
      schedule:
        interval: weekly
      cooldown:
        default-days: 7

    - package-ecosystem: npm
      directory: "/"
      schedule:
        interval: weekly
      cooldown:
        default-days: 7

    - package-ecosystem: github-actions
      directory: "/"
      schedule:
        interval: weekly
      cooldown:
        default-days: 7
YAML
say "  ✓ Created .github/dependabot.yml", :green

# Create .env.template for environment variables
create_file ".env.template", <<~ENV
  # Rails
  RAILS_MASTER_KEY=

  # Database
  DATABASE_URL=

  # Redis (for Solid Queue/Cache/Cable in production)
  REDIS_URL=

  # Email
  MAILER_FROM_ADDRESS=noreply@example.com
  SMTP_ADDRESS=
  SMTP_PORT=587
  SMTP_DOMAIN=
  SMTP_USERNAME=
  SMTP_PASSWORD=
  SMTP_AUTHENTICATION=plain
  SMTP_TLS=true

  # Web
  RAILS_MAX_THREADS=5
  WEB_CONCURRENCY=2
  BASE_URL=

  # Deployment
  KAMAL_REGISTRY_USERNAME=
  KAMAL_REGISTRY_PASSWORD=
ENV

# Update .gitignore
append_to_file ".gitignore", <<~GITIGNORE

  # Environment variables
  .env
  .env.local
  .env.*.local

  # Lefthook
  .lefthook-local.yml

  # Letter opener emails
  tmp/letter_opener/
GITIGNORE

# Create .env file with starter values
create_file ".env", <<~ENV
  # Development environment variables
  # Copy from .env.template and fill in your values

  RAILS_MAX_THREADS=5
  WEB_CONCURRENCY=2
ENV

# Create Procfile for local development
create_file "Procfile.dev", <<~PROCFILE
  web: bundle exec thrust bin/rails server
  queue: bundle exec rake solid_queue:start
  cable: bundle exec rake solid_cable:start
PROCFILE
