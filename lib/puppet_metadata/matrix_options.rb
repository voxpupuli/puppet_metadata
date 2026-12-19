# frozen_string_literal: true

module PuppetMetadata
  # Command line options shared by every command rendering a TestMatrix
  module MatrixOptions
    # @param [OptionParser] opts The parser to register the options on
    # @param [Hash] options The hash to store the parsed values into
    def self.define(opts, options)
      opts.on('-c', '--collection VALUE', 'Limit GitHub jobs to only test this specific collection') { |opt| options[:collection] = opt }
      opts.on('-d', '--domain VALUE', 'the domain for the box, only used when --use-fqdn is set to true') { |opt| options[:domain] = opt }
      opts.on('--minimum-major-puppet-version VERSION', "Don't create actions for Puppet versions less than this major version") { |opt| options[:minimum_major_puppet_version] = opt }
      opts.on('--beaker-facter FACT:LABEL:VALUES', 'Expand the matrix based on a fact. Separate values using commas') do |opt|
        if opt != 'false'
          fact, label, values = opt.split(':', 3)
          label = fact if !label || label.empty?
          raise OptionParser::InvalidArgument unless values

          options[:beaker_facter] = [fact, label, values.split(',')]
        end
      end
      opts.on('--beaker-hosts HOSTNAME:ROLES;HOSTNAME:ROLES;...', 'Expand the setfile string to create multiple hosts with custom roles. Roles string; see beaker-hostgenerator') do |opt|
        if opt != 'false'
          beaker_hosts = {}
          opt.split(';').each do |host|
            hostname, roles = host.split(':', 2)
            beaker_hosts[hostname] = roles
          end
          options[:beaker_hosts] = beaker_hosts unless beaker_hosts.empty?
        end
      end
    end
  end
end
