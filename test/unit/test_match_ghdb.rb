##
# This file is part of WhatWeb and may be subject to
# redistribution and commercial restrictions. Please see the WhatWeb
# web site for more information on licensing and terms of use.
# https://morningstarsecurity.com/research/whatweb
##
require 'minitest/autorun'
require './lib/whatweb'
require './lib/messages'

class TestMatchGhdb < Minitest::Test
  def test_intitle_unquoted
    body = '<html><title>Umbraco</title></html>'
    assert match_ghdb('intitle:Umbraco', body, {}, 200, URI('http://example.com/'))
    refute match_ghdb('intitle:Umbraco', '<title>Other</title>', {}, 200, URI('http://example.com/'))
  end

  def test_intitle_quoted
    body = '<title>Proxmox Backup Server - Login</title>'
    assert match_ghdb('intitle:"Proxmox Backup Server"', body, {}, 200, URI('http://example.com/'))
  end

  def test_filetype
    assert match_ghdb('filetype:nsf', '', {}, 200, URI('http://example.com/names.nsf'))
    refute match_ghdb('filetype:nsf', '', {}, 200, URI('http://example.com/index.html'))
  end

  def test_intitle_with_body_word
    ghdb = '+intitle:Piwik "JavaScript must be enabled"'
    body = '<title>Piwik</title><p>JavaScript must be enabled</p>'
    assert match_ghdb(ghdb, body, {}, 200, URI('http://example.com/'))
  end
end
