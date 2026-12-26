##
# This file is part of WhatWeb and may be subject to
# redistribution and commercial restrictions. Please see the WhatWeb
# web site for more information on licensing and terms of use.
# https://morningstarsecurity.com/research/whatweb
##
Plugin.define do
name "SLiMS"
authors [
  "syadsyaa", # 2026-12-26
]
version "0.1"
description "SLiMS (Senayan Library Management System) is an open source library management system (ILS) developed by the Senayan Developer Community in Indonesia."
website "https://slims.web.id/"

# Matches #
matches [

# Version Detection # Meta Generator
{ :version=>/<meta name="generator" content="SLiMS ([^"\s]+)[^"]*">/ },

# Footer # Powered by SLiMS
{ :regexp=>/Powered by <code>SLiMS<\/code>/ },

# Footer # Senayan Developer Community
{ :text=>"Senayan Developer Community" },

# Footer link to slims.web.id
{ :regexp=>/https?:\/\/slims\.web\.id\/web\/pages\/(?:about|support-us)\// },

# Footer navigation links
{ :certainty=>75, :regexp=>/index\.php\?p=(?:libinfo|services|librarian|member)\b/ },

# Cover thumbnail generator
{ :certainty=>75, :regexp=>/lib\/minigalnano\/createthumb\.php\?filename=/ },

]

end
