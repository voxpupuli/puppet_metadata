# frozen_string_literal: true

require 'spec_helper'
require 'puppet_metadata/command/gitlab_ci'
require 'optparse'
require 'yaml'

describe GitlabCiCommand do
  subject(:command) { described_class.new([], filename: 'metadata.json') }

  let(:requirements) { [{ name: 'openvox', version_requirement: '>= 8.0.0 < 9.0.0' }] }

  before do
    # GitHub annotations must not end up in the YAML on stdout
    stub_const('ENV', ENV.to_h.merge('GITHUB_ACTIONS' => 'true'))
    metadata = {
      author: 'test',
      license: 'MIT',
      name: 'test-module',
      version: '1.0.0',
      summary: 'Test Module',
      source: 'https://example.com',
      dependencies: [],
      requirements: requirements,
      operatingsystem_support: [{ operatingsystem: 'CentOS', operatingsystemrelease: ['7'] }],
    }
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with('metadata.json').and_return(JSON.generate(metadata))
  end

  it 'parses its own options' do
    options = {}
    described_class.parser(options).parse(%w[--include a.yml --include b.yml --unit-template .u --beaker-template .b])
    expect(options).to eq(includes: %w[a.yml b.yml], unit_template: '.u', beaker_template: '.b')
  end

  it 'writes the pipeline to stdout and skipped EOL systems to stderr' do
    expect { command.run }
      .to output(/Skipping EOL operating system CentOS 7/).to_stderr
      .and output(satisfy { |yaml| YAML.safe_load(yaml).keys == ['Unit OpenVox 8 (Ruby 3.2)'] }).to_stdout
  end

  {
    'only unsupported Puppet versions' => [{ name: 'puppet', version_requirement: '>= 6.0.0 < 7.0.0' }],
    'no requirements' => [],
  }.each do |description, reqs|
    context "with #{description}" do
      let(:requirements) { reqs }

      it 'exits with an error' do
        expect { command.run }
          .to raise_error(SystemExit) { |error| expect(error.status).to eq(1) }
          .and output(/No unit or acceptance jobs could be generated from metadata.json/).to_stderr
          .and output('').to_stdout
      end
    end
  end
end
