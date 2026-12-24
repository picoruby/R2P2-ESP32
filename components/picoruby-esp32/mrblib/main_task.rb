require 'machine'
require 'watchdog'
Watchdog.disable
require 'shell'
STDIN = IO.new
STDOUT = IO.new

# The gems that build_config/*-esp-picoruby.rb initializes on require were once
# initialized at boot, so programs use them without a require. Require the gem
# when its constant is missing. (On mruby/c a require is always necessary.)
if RUBY_ENGINE == 'mruby'
  class Module # rubocop:disable Style/Documentation
    alias __const_missing const_missing

    # A case, not a Hash constant: its table stays in flash
    def const_missing(name) # rubocop:disable Metrics/CyclomaticComplexity, Metrics/MethodLength
      feature = case name
                when :TCPSocket, :TCPServer, :UDPSocket, :SSLSocket, :SSLContext,
                     :Socket, :BasicSocket, :Addrinfo, :SocketError, :EOFError
                  'socket'
                when :Net
                  require 'net/ntp'
                  'net/mqtt'
                when :MbedTLS then 'mbedtls'
                when :Base64 then 'base64'
                when :I2C then 'i2c'
                when :SPI then 'spi'
                when :ADC then 'adc'
                when :UART then 'uart'
                when :PWM then 'pwm'
                when :RMT then 'rmt'
                when :PulseCounter then 'pulse_counter'
                when :SK6812 then 'adafruit_sk6812'
                when :PicoLine then 'picoline'
                when :Vim then 'vim'
                end
      # require returns false for a gem that is there: the constant is not its
      return __const_missing(name) unless feature && require(feature)

      Object.const_get(name)
    end
  end
end

# Setup flash disk
begin
  STDIN.echo = false
  puts 'Initializing FLASH disk as the root volume... '
  Shell.setup_root_volume(:flash, label: 'storage')
  Shell.setup_system_files
  puts 'Available'
rescue StandardError => e
  puts 'Not available'
  puts "#{e.message} (#{e.class})"
rescue Exception => e
  puts "FATAL: #{e.message} (#{e.class})"
end

begin
  if Machine.wifi_available?
    ARGV[0] = '--check-auto-connect'
    begin
      load '/bin/wifi_connect'
    rescue Exception => e
      puts "wifi_connect failed: #{e.message} (#{e.class})"
    end
    ARGV.clear
  end

  GC.start

  if File.exist?('/home/app.mrb')
    puts 'Loading app.mrb'
    load '/home/app.mrb'
  elsif File.exist?('/home/app.rb')
    puts 'Loading app.rb'
    load '/home/app.rb'
  end

  GC.start

  $shell = Shell.new(clean: true)
  puts "Starting shell...\n\n"

  $shell.show_logo
  $shell.start
rescue StandardError => e
  puts "#{e.message} (#{e.class})"
rescue Exception => e
  puts "FATAL: #{e.message} (#{e.class})"
end
