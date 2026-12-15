##
# This file is part of WhatWeb and may be subject to
# redistribution and commercial restrictions. Please see the WhatWeb
# web site for more information on licensing and terms of use.
# https://morningstarsecurity.com/research/whatweb
##
Plugin.define do
  name "MeekoJS"
  authors [
    "Diego Otayza", # 2026-12-15
  ]
  version "0.1"
  description "MeekoJS is an open-source TypeScript web framework with server-side rendering, hydration and static generation."
  website "https://meekojs.com"

  matches [
    { :name => "X-Powered-By header", :search => "headers[x-powered-by]", :regexp => /^MeekoJS$/ },
    { :name => "Meta generator", :regexp => /<meta name="generator" content="MeekoJS">/i },
    { :name => "Hydration payload", :regexp => /<script[^>]+id="meeko-payload"/ },
  ]
end
