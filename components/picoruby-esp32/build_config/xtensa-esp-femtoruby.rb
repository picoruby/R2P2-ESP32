MRuby::CrossBuild.new('esp32-femtoruby') do |conf|
  conf.toolchain('gcc')

  conf.cc.command = "xtensa-#{ENV.fetch('CONFIG_IDF_TARGET', nil)}-elf-gcc"
  conf.linker.command = "xtensa-#{ENV.fetch('CONFIG_IDF_TARGET', nil)}-elf-ld"
  conf.archiver.command = "xtensa-#{ENV.fetch('CONFIG_IDF_TARGET', nil)}-elf-ar"

  conf.cc.host_command = 'gcc'
  conf.cc.flags << '-Wall'
  conf.cc.flags << '-Wno-format'
  conf.cc.flags << '-Wno-unused-function'
  conf.cc.flags << '-Wno-maybe-uninitialized'
  conf.cc.flags << '-mlongcalls'

  conf.cc.defines << 'MRBC_TICK_UNIT=10'
  conf.cc.defines << 'MRBC_TIMESLICE_TICK_COUNT=1'
  conf.cc.defines << 'MRBC_USE_FLOAT=2'
  conf.cc.defines << 'MRBC_CONVERT_CRLF=1'
  conf.cc.defines << 'USE_FAT_FLASH_DISK'
  conf.cc.defines << 'PICORB_PLATFORM_ESP32'
  conf.cc.defines << 'PICORB_INT64'
  conf.cc.defines << 'NDEBUG'
  conf.cc.defines << 'MRBC_TASK_SCHEDULER_HOOK'
  conf.cc.defines << 'PM_ARENA_INITIAL_SIZE=2048'
  conf.cc.defines << 'PM_CONSTANT_POOL_MIN_CAPACITY=128'
  conf.cc.defines << 'USE_WIFI' if ENV['USE_WIFI']
  conf.cc.defines << 'MAX_SYMBOLS_COUNT=2000' if ENV['CONFIG_BT_NIMBLE_ENABLED'] == 'y'

  conf.femtoruby(alloc_libc: false)
  conf.gembox 'minimum'
  conf.gembox 'core'
  conf.gembox 'shell'

  # stdlib
  conf.gem core: 'picoruby-rng'
  conf.gem core: 'picoruby-base64'
  conf.gem core: 'picoruby-yaml'

  # peripherals
  conf.gem core: 'picoruby-gpio'
  conf.gem core: 'picoruby-i2c'
  conf.gem core: 'picoruby-spi'
  conf.gem core: 'picoruby-adc'
  conf.gem core: 'picoruby-uart'
  conf.gem core: 'picoruby-pwm'
  conf.gem core: 'picoruby-irq'

  if ENV['CONFIG_BT_NIMBLE_ENABLED'] == 'y'
    conf.gem core: 'picoruby-ble'
    conf.gem core: 'picoruby-ble-uart'
  end

  # others
  conf.gem core: 'picoruby-esp32'
  conf.gem core: 'picoruby-rmt'
  conf.gem core: 'picoruby-pulse_counter'
  conf.gem core: 'picoruby-mbedtls'
  conf.gem core: 'picoruby-socket'
  conf.gem core: 'picoruby-network'
  conf.gem core: 'picoruby-net-mqtt'
  conf.gem core: 'picoruby-adafruit_sk6812'
  conf.gem core: 'picoruby-net-ntp'
end
