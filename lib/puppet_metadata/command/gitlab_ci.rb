# frozen_string_literal: true

require 'yaml'

# Generate a GitLab child pipeline from the metadata
class GitlabCiCommand < PuppetMetadata::BaseCommand
  def self.parser(options)
    OptionParser.new do |opts|
      opts.set_program_name 'Generate a GitLab child pipeline'
      PuppetMetadata::MatrixOptions.define(opts, options)
      opts.on('--unit-template NAME', 'Job template extended by unit jobs (default: .puppet-unit)') do |value|
        options[:unit_template] = value
      end
      opts.on('--beaker-template NAME', 'Job template extended by acceptance jobs (default: .puppet-beaker)') do |value|
        options[:beaker_template] = value
      end
      opts.on('--include PATH', 'Local file defining the template jobs, included in the pipeline; can be repeated') do |value|
        (options[:includes] ||= []) << value
      end
    end
  end

  def run
    pipeline = metadata.gitlab_ci(@options).pipeline

    if pipeline.except('include').empty?
      warn "No unit or acceptance jobs could be generated from #{filename}"
      exit 1
    end

    $stdout.write(YAML.dump(pipeline))
  end
end
