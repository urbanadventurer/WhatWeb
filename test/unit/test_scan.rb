##
# This file is part of WhatWeb and may be subject to
# redistribution and commercial restrictions. Please see the WhatWeb
# web site for more information on licensing and terms of use.
# https://morningstarsecurity.com/research/whatweb
##
require 'minitest/autorun'
require 'tmpdir'
require 'tempfile'
require 'socket'
require './lib/whatweb'
require './lib/messages'
require './lib/simple_cookie_jar'
require './lib/logging'
require './lib/logging/xml'

class WhatWebTest < Minitest::Test

  def setup
    @test_host = 'whatweb.net'
  end

  #
  # @note test public methods
  #
  def test_public_methods
    assert_equal(true, WhatWeb::Scan.public_method_defined?(:scan))
    assert_equal(true, WhatWeb::Scan.public_method_defined?(:add_target))
    assert_equal(true, WhatWeb::Scan.public_method_defined?(:scan_from_plugin))
  end

  #
  # @note test private methods
  #
  def test_private_methods
    assert_equal(true, WhatWeb::Scan.private_method_defined?(:prepare_target))
    assert_equal(true, WhatWeb::Scan.private_method_defined?(:make_target_list))
  end

  def test_missing_input_file
    err = assert_raises(RuntimeError) do
      WhatWeb::Scan.new([], input_file: '/tmp/whatweb-missing-targets-does-not-exist.txt')
    end
    assert_match(/Input file not found/, err.message)
  end

  def test_input_file_targets
    path = File.join(Dir.tmpdir, "whatweb-targets-#{Process.pid}.txt")
    File.write(path, "# comment\nexample.com\n\n")
    scanner = WhatWeb::Scan.new([], input_file: path)
    assert(scanner)
  ensure
    File.delete(path) if path && File.exist?(path)
  end

  def test_invalid_url
    assert_raises 'No targets selected' do
      WhatWeb::Scan.new(nil)
    end
    assert_raises 'No targets selected' do
      WhatWeb::Scan.new('')
    end
    assert_raises 'No targets selected' do
      WhatWeb::Scan.new([])
    end
    assert_raises 'No targets selected' do
      WhatWeb::Scan.new({})
    end
    assert_raises 'No targets selected' do
      WhatWeb::Scan.new([[]])
    end
    assert_raises 'No targets selected' do
      WhatWeb::Scan.new([{}])
    end
  end

  def test_request_headers_do_not_mutate_global_cookie
    previous_headers = $CUSTOM_HEADERS
    previous_jar = defined?($COOKIE_JAR) ? $COOKIE_JAR : nil
    previous_no_cookies = defined?($NO_COOKIES) ? $NO_COOKIES : nil
    $NO_COOKIES = false
    $CUSTOM_HEADERS = { 'Cookie' => 'user=1' }
    $COOKIE_JAR = SimpleCookieJar.new(max_domains: 10)
    $COOKIE_JAR.add_cookies('session=abc', 'https://example.com')

    headers = Target.new('https://example.com/').request_headers
    assert_match(/user=1/, headers['Cookie'])
    assert_match(/session=abc/, headers['Cookie'])
    assert_equal('user=1', $CUSTOM_HEADERS['Cookie'])
  ensure
    $CUSTOM_HEADERS = previous_headers || {}
    $COOKIE_JAR = previous_jar
    $NO_COOKIES = previous_no_cookies
  end

  def test_parse_proxy_ipv6_bracketed
    host, port = Helper.parse_host_port('[::1]:8080', 8080)
    assert_equal('::1', host)
    assert_equal(8080, port)
  end

  def test_parse_proxy_ipv6_bracketed_default_port
    host, port = Helper.parse_host_port('[2001:db8::1]', 8080)
    assert_equal('2001:db8::1', host)
    assert_equal(8080, port)
  end

  def test_parse_proxy_ipv4_host_port
    host, port = Helper.parse_host_port('127.0.0.1:3128', 8080)
    assert_equal('127.0.0.1', host)
    assert_equal(3128, port)
  end

  def test_parse_proxy_bare_ipv6_keeps_default_port
    host, port = Helper.parse_host_port('2001:db8::10:3128', 8080)
    assert_equal('2001:db8::10:3128', host)
    assert_equal(8080, port)
  end

  def test_parse_proxy_bare_ipv6_numeric_hextet
    host, port = Helper.parse_host_port('2001:db8::1', 8080)
    assert_equal('2001:db8::1', host)
    assert_equal(8080, port)
  end

  def test_xml_escape_drops_noncharacters
    path = File.join(Dir.tmpdir, "whatweb-xml-#{Process.pid}.xml")
    logger = LoggingXML.new(path)
    escaped = logger.escape("ok\uFFFEtitle\uFFFF")
    assert_equal('oktitle', escaped)
    assert_equal('日本語', logger.escape('日本語'))
  ensure
    logger.close if logger
    File.delete(path) if path && File.exist?(path)
  end

  def test_file_plugin_respects_name_exclusion
    path = File.join(Dir.tmpdir, "whatweb-title-#{Process.pid}.html")
    File.write(path, '<html><title>Hello</title></html>')
    included = `./whatweb --color=never --no-errors -p plugins/title.rb #{path}`
    excluded = `./whatweb --color=never --no-errors -p plugins/title.rb,-Title #{path}`
    assert_match(/Title\[Hello\]/, included)
    refute_match(/Title\[/, excluded)
  ensure
    File.delete(path) if path && File.exist?(path)
  end

  def test_proxmox_version_ignores_json_field_order
    ve = /"version"\s*:\s*"\K[^"]+(?="[^}]*"release"\s*:\s*"\d)|"release"\s*:\s*"\d[^"]*"[^}]*"version"\s*:\s*"\K[^"]+/
    pbs = /"version"\s*:\s*"\K[^"]+(?="[^}]*"release"\s*:\s*"[a-z])|"release"\s*:\s*"[a-z][^"]*"[^}]*"version"\s*:\s*"\K[^"]+/
    assert_equal(['8.4.0'], '{"data":{"version":"8.4.0","release":"1"}}'.scan(ve))
    assert_equal(['8.4.0'], '{"data":{"release":"1","version":"8.4.0"}}'.scan(ve))
    assert_equal(['3.2.1'], '{"data":{"release":"bookworm","version":"3.2.1"}}'.scan(pbs))
    assert_equal(['3.2.1'], '{"data":{"version":"3.2.1","release":"bookworm"}}'.scan(pbs))
  end

  def test_ten_parse_errors_do_not_nil_the_target_list
    previous = defined?($NO_ERRORS) ? $NO_ERRORS : nil
    $NO_ERRORS = true
    WhatWeb::Scan.new(Array.new(10, '::::not-a-url'))
  ensure
    $NO_ERRORS = previous
  end

  def test_scanner
    scanner = WhatWeb::Scan.new(@test_host)
    assert(scanner)
  end

  def targets_for(input)
    WhatWeb::Scan.new(input).instance_variable_get(:@targets)
  end

  def test_ipv6_with_port_is_not_dual_scanned
    targets = targets_for('[::1]:8080')
    assert(targets.any? { |u| u.start_with?('http://[::1]:8080') })
    refute(targets.any? { |u| u.start_with?('https://') })
  end

  def test_ipv4_with_port_is_not_dual_scanned
    targets = targets_for('192.168.1.1:8080')
    assert(targets.any? { |u| u.start_with?('http://192.168.1.1:8080') })
    refute(targets.any? { |u| u.start_with?('https://') })
  end

  def test_unbracketed_ipv6_with_path_is_wrapped
    targets = targets_for('2001:db8::1/foo')
    assert(targets.any? { |u| u.include?('[2001:db8::1]') && u.include?('/foo') }, targets.inspect)
  end

  def test_bracketed_ipv6_without_port_is_dual_scanned
    targets = targets_for('[::1]')
    assert(targets.any? { |u| u.start_with?('http://[::1]') })
    assert(targets.any? { |u| u.start_with?('https://[::1]') })
  end

  def test_md5sum_of_binary_response
    body = "\x00\x00\x01\x00\xff\xfe".b
    server = TCPServer.new('127.0.0.1', 0)
    Thread.new do
      client = server.accept
      client.readpartial(4096)
      client.write("HTTP/1.1 200 OK\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n")
      client.write(body)
      client.close
    end

    target = Target.new("http://127.0.0.1:#{server.addr[1]}/favicon.ico")
    target.open
    assert_equal(Digest::MD5.hexdigest(body), target.md5sum)
  ensure
    server.close if server
  end

  def test_md5sum_of_binary_file
    body = "\x00\x00\x01\x00\xff\xfe".b
    ['', "HTTP/1.1 200 OK\r\n\r\n"].each do |head|
      Tempfile.create('whatweb') do |file|
        File.binwrite(file.path, head + body)

        target = Target.new(file.path)
        target.open
        assert_equal(Digest::MD5.hexdigest(body), target.md5sum)
      end
    end
  end

  def test_scan
    max_redirects = 5
    plugins = PluginSupport.load_plugins
    assert(plugins)

    scanner = WhatWeb::Scan.new(@test_host, max_threads: 25)

    scanner.scan do |target|
      assert(target)
      result = WhatWeb::Parser.run_plugins(target, plugins, scanner: scanner)
      assert(result)

      WhatWeb::Redirect.new(target, scanner, max_redirects)

      whatweb_result = WhatWeb::Parser.parse(target, result)
      assert(whatweb_result['target'])
      assert(whatweb_result['status'])
      assert(whatweb_result['result'])
      countries = whatweb_result['result'].select { |a| a[0] == 'Country' }
      assert_equal('Country', countries.first[0])
    end
  end 
end
