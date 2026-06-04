# frozen_string_literal: true

module SinatraPrompt
  class Prompt
    class << self
      def formatted_env
        Pry::Helpers::Text.green(ENV.fetch('APP_ENV', nil))
      end

      def project_name
        'Teyca'
      end
    end
  end

  desc = "Includes the current Sinatra environment and project folder name.\n" \
         "[1] [project_name][ENV['APP_ENV']] pry(main)>"
  Pry::Prompt.add('sinatra', desc) do |target_self, nest_level, pry, sep|
    "[#{pry.input_ring.size}] " \
      "[#{Prompt.project_name}][#{Prompt.formatted_env}] " \
      "#{pry.config.prompt_name}(#{Pry.view_clip(target_self)})" \
      "#{":#{nest_level}" unless nest_level.zero?}#{sep} "
  end
end
