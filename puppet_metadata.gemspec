# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name        = 'puppet_metadata'
  s.version     = '6.4.0'
  s.authors     = ['Vox Pupuli', 'Ewoud Kohl van Wijngaarden']
  s.email       = ['voxpupuli@groups.io']
  s.homepage    = 'https://github.com/voxpupuli/puppet_metadata'
  s.summary     = 'Data structures for the Puppet Metadata'
  s.description = 'A package that provides abstractions for the Puppet Metadata'
  s.licenses    = 'Apache-2.0'

  s.required_ruby_version = Gem::Requirement.new('>= 3.2', '< 5')

  s.executables << 'puppet-metadata'
  s.executables << 'update_eol_dates'

  # Deprecated executables
  s.executables << 'metadata2gha'
  s.executables << 'setfiles'

  s.files = Dir['lib/**/*.rb', 'data/eol_dates.json']
  s.extra_rdoc_files = ['README.md']
  s.rdoc_options << '--main' << 'README.md'

  s.add_dependency 'beaker-hostgenerator', '>= 3.9.0', '< 4'
  s.add_dependency 'metadata-json-lint', '>= 2.0', '< 6'
  s.add_dependency 'semantic_puppet', '~> 1.0'

  s.add_development_dependency 'rake', '~> 13.0'
  s.add_development_dependency 'rdoc', '>= 6.0', '< 9'
  s.add_development_dependency 'rspec', '~> 3.0'
  s.add_development_dependency 'rspec-its', '>= 1.0', '< 3' # 2.x requires Ruby 3. We allow 1.x because we still support Ruby 2.7
  s.add_development_dependency 'voxpupuli-rubocop', '~> 5.3.0'
  s.add_development_dependency 'yard', '~> 0.9'
end
