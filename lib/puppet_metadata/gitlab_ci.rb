# frozen_string_literal: true

module PuppetMetadata
  # Render the GitHub Actions matrices as a GitLab child pipeline. Every job
  # only sets variables and extends a template job defined by the module.
  class GitlabCi
    attr_reader :metadata, :options

    # @param [PuppetMetadata::Metadata] metadata
    # @param [Hash] options
    def initialize(metadata, options)
      @metadata = metadata
      @options  = options
    end

    # @param [Date] at
    #   The date used to exclude EOL operating systems
    # @return [Hash[String, Any]] The pipeline, ready to be dumped as YAML
    def pipeline(at = nil)
      return {} if metadata.requirements_with_major_versions.empty?

      outputs = GithubActions.new(metadata, options, warner: ->(message) { warn message }).outputs(at)
      pipeline = {}
      pipeline['include'] = options[:includes].map { |path| { 'local' => path } } if options[:includes]&.any?

      # The unit test matrix is built from the first requirement, see GithubActions
      requirement = metadata.requirements_with_major_versions.keys.first
      label = (requirement == 'openvox') ? 'OpenVox' : requirement.capitalize
      outputs[:puppet_unit_test_matrix].each do |entry|
        variables = {
          'RUBY_VERSION' => entry[:ruby],
          "#{requirement.upcase}_GEM_VERSION" => "~> #{entry[:puppet]}.0",
        }
        pipeline["Unit #{label} #{entry[:puppet]} (Ruby #{entry[:ruby]})"] = job(options[:unit_template] || '.puppet-unit', variables)
      end

      outputs[:puppet_beaker_test_matrix].each do |entry|
        pipeline[entry[:name]] = job(options[:beaker_template] || '.puppet-beaker', entry[:env])
      end

      pipeline
    end

    private

    def job(template, variables)
      { 'extends' => template, 'variables' => variables }
    end
  end
end
