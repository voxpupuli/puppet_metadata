# frozen_string_literal: true

require 'spec_helper'
require 'yaml'

describe PuppetMetadata::GitlabCi do
  subject(:pipeline) { described_class.new(parsed_metadata, options).pipeline(at) }

  let(:parsed_metadata) { PuppetMetadata::Metadata.new(JSON.parse(JSON.dump(metadata))) }
  let(:at) { Date.new(2020, 1, 1) }
  let(:options) { {} }
  let(:requirements) { [{ name: 'openvox', version_requirement: '>= 7.0.0 < 9.0.0' }] }
  let(:metadata) do
    {
      author: 'federation',
      license: 'MIT',
      name: 'federation-voyager',
      version: '1.0.0',
      dependencies: [],
      summary: 'USS Voyager',
      source: 'https://example.com/federation/voyager',
      requirements: requirements,
      operatingsystem_support: [
        { operatingsystem: 'Archlinux' },
        { operatingsystem: 'CentOS', operatingsystemrelease: %w[7 8 9] },
        { operatingsystem: 'Debian', operatingsystemrelease: %w[11 12] },
      ],
    }
  end

  it 'renders a unit job extending the unit template' do
    expect(pipeline['Unit OpenVox 8 (Ruby 3.2)']).to eq(
      'extends' => '.puppet-unit',
      'variables' => { 'RUBY_VERSION' => '3.2', 'OPENVOX_GEM_VERSION' => '~> 8.0' },
    )
  end

  context 'with a puppet requirement' do
    let(:requirements) { [{ name: 'puppet', version_requirement: '>= 7.0.0 < 9.0.0' }] }

    it 'sets PUPPET_GEM_VERSION' do
      expect(pipeline['Unit Puppet 8 (Ruby 3.2)']['variables']).to include('PUPPET_GEM_VERSION' => '~> 8.0')
    end
  end

  it 'renders a beaker job extending the beaker template' do
    expect(pipeline['OpenVox 8 - Debian 12']).to eq(
      'extends' => '.puppet-beaker',
      'variables' => { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'debian12-64{hostname=debian12-64-openvox8}' },
    )
  end

  [
    {},
    { beaker_facter: ['mongodb', 'MongoDB', %w[4.4 5.0]] },
  ].each do |extra|
    context "with options #{extra}" do
      let(:options) { extra }

      it 'has the same jobs as the GitHub Actions matrices' do
        github = PuppetMetadata::GithubActions.new(parsed_metadata, options).outputs(at)
        unit_jobs = pipeline.keys.grep(/\AUnit /)
        expect(unit_jobs.size).to eq(github[:puppet_unit_test_matrix].size)
        expect(pipeline.keys - unit_jobs).to match_array(github[:puppet_beaker_test_matrix].map { |job| job[:name] })
      end
    end
  end

  context 'with includes and custom templates' do
    let(:options) { { includes: ['.gitlab/ci/puppet.yml'], unit_template: '.unit', beaker_template: '.beaker' } }

    it 'includes the files first and uses the templates' do
      expect(pipeline.first).to eq(['include', [{ 'local' => '.gitlab/ci/puppet.yml' }]])
      expect(pipeline.except('include').values.map { |job| job['extends'] }.uniq).to contain_exactly('.unit', '.beaker')
    end
  end

  context 'with a facter label containing YAML special characters' do
    let(:options) { { beaker_facter: ['mongodb', 'MongoDB: version', %w[4.4]] } }

    it 'survives a YAML round trip with string keys and values only' do
      expect(YAML.safe_load(YAML.dump(pipeline))).to eq(pipeline)
    end
  end
end
