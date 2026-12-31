# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'homeassistant' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'homeassistant':
          location_name => 'Acceptance Home',
          latitude      => 52.52,
          longitude     => 13.405,
          elevation     => 34,
          unit_system   => 'metric',
          time_zone     => 'Europe/Berlin',
        }
      PUPPET
    end
  end

  describe user('homeassistant') do
    it { is_expected.to exist }
    it { is_expected.to belong_to_group 'homeassistant' }
  end

  describe file('/etc/homeassistant/configuration.yaml') do
    it { is_expected.to be_file }
    its(:content) { is_expected.to match(%r{^  name: Acceptance Home$}) }
    its(:content) { is_expected.to match(%r{^  time_zone: Europe/Berlin$}) }
  end

  describe file('/srv/homeassistant/bin/hass') do
    it { is_expected.to be_executable }
  end

  describe service('homeassistant') do
    it { is_expected.to be_enabled }
    it { is_expected.to be_running }
  end

  describe port(8123) do
    # Home Assistant takes a while to bootstrap on first start
    before(:all) { shell('timeout 300 sh -c "until ss -tln | grep -q :8123; do sleep 5; done"', acceptable_exit_codes: [0, 124]) }

    it { is_expected.to be_listening }
  end
end
