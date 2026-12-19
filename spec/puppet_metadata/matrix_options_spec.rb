# frozen_string_literal: true

require 'spec_helper'
require 'optparse'

describe PuppetMetadata::MatrixOptions do
  def parse(*args)
    options = {}
    parser = OptionParser.new { |opts| described_class.define(opts, options) }
    parser.parse(args)
    options
  end

  it 'parses --beaker-facter with a label' do
    expect(parse('--beaker-facter', 'mongodb_repo_version:MongoDB:4.4,5.0')[:beaker_facter])
      .to eq(['mongodb_repo_version', 'MongoDB', ['4.4', '5.0']])
  end

  it 'defaults the --beaker-facter label to the fact' do
    expect(parse('--beaker-facter', 'fact::1,2')[:beaker_facter]).to eq(['fact', 'fact', %w[1 2]])
  end

  it 'ignores --beaker-facter false' do
    expect(parse('--beaker-facter', 'false')).not_to have_key(:beaker_facter)
  end

  it 'rejects --beaker-facter without values' do
    expect { parse('--beaker-facter', 'fact') }.to raise_error(OptionParser::InvalidArgument)
  end

  it 'parses --beaker-hosts' do
    expect(parse('--beaker-hosts', 'foo:primary.ma;bar:secondary.a')[:beaker_hosts])
      .to eq('foo' => 'primary.ma', 'bar' => 'secondary.a')
  end

  it 'parses --collection, --domain and --minimum-major-puppet-version' do
    expect(parse('--collection', 'openvox8', '--domain', 'example.com', '--minimum-major-puppet-version', '8'))
      .to eq(collection: 'openvox8', domain: 'example.com', minimum_major_puppet_version: '8')
  end
end
