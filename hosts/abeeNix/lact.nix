# LACT settings for this PC's RX 9070 XT, copied from the GUI-written /etc/lact/config.yaml.
# This makes /etc/lact/config.yaml read-only: change settings here, not in the LACT GUI.
#
# Written as raw YAML instead of services.lact.settings: pkgs.formats.yaml quotes numeric map
# keys ('40': 0.3), and LACT rejects them ("invalid type: string \"40\", expected i32").
let
  config = ''
    version: 7
    daemon:
      log_level: info
      admin_group: wheel
      disable_clocks_cleanup: false
    apply_settings_timer: 5
    gpus:
      1002:7550-148C:2435-0000:03:00.0:
        fan_control_enabled: false
        fan_control_settings:
          mode: curve
          static_speed: 0.5
          temperature_key: edge
          interval_ms: 500
          curve:
            40: 0.3
            50: 0.35
            60: 0.59
            70: 0.8
            80: 1.0
          spindown_delay_ms: 5000
          change_threshold: 2
        pmfw_options:
          acoustic_limit: 2700
          target_temperature: 80
          zero_rpm: true
        power_cap: 300.0
        # VR power profile (index 4 in pp_power_profile_mode): keeps the GPU clock from dropping
        # between frames, which SteamVR streaming needs. amdgpu only accepts a profile change
        # while the performance level is "manual".
        performance_level: manual
        power_profile_mode_index: 4
        max_memory_clock: 1350
        gpu_clock_offsets:
          0: -50
        voltage_offset: -40
    current_profile: null
    auto_switch_profiles: false
  '';
in
{
  environment.etc."lact/config.yaml".text = config;
  # Same as the upstream module does for services.lact.settings: restart lactd when the config changes.
  systemd.services.lactd.restartTriggers = [ config ];
}
