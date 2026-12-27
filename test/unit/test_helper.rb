##
# This file is part of WhatWeb and may be subject to
# redistribution and commercial restrictions. Please see the WhatWeb
# web site for more information on licensing and terms of use.
# https://morningstarsecurity.com/research/whatweb
##
require 'minitest/autorun'
require_relative '../../lib/helper'

class TestHelper < Minitest::Test
  def test_word_wrap_first_word_as_long_as_width
    assert_equal ['abcdefghij '], Helper.word_wrap('abcdefghij', 10)
  end

  def test_word_wrap_first_word_longer_than_width
    assert_equal %w[abcdefghij klmno] + ['short '], Helper.word_wrap('abcdefghijklmno short', 10)
  end

  def test_word_wrap_packs_short_words
    assert_equal ['one two ', 'three '], Helper.word_wrap('one two three', 8)
  end
end
