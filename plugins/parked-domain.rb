##
# This file is part of WhatWeb and may be subject to
# redistribution and commercial restrictions. Please see the WhatWeb
# web site for more information on licensing and terms of use.
# https://morningstarsecurity.com/research/whatweb
##
Plugin.define do
name "Parked-Domain"
authors [
  "Brendan Coles <bcoles@gmail.com>", # 2010-08-14
  # v0.2 # 2011-03-06 # Added matches for multiple hosts. 
  "Matthias Tosch <service@emailsherlock.com>", # v0.3 # 2026-12-10 # Added current parking networks, marketplaces and registrar landers.
]
version "0.3"
description "This plugin recognises parked domains: web hosts who allow domain parking, parking networks, domain marketplaces and registrar placeholder pages."



# Matches #
matches [

# Sedo
{ :string=>'Sedo', :search=>"headers[server]", :regexp=>/^Parking\//i },
{ :string=>'Sedo', :search=>"headers[location]", :regexp=>/sedo(?:parking)?\.com\/search\//i },
{ :string=>'Sedo', :regexp=>/img\.sedoparking\.com\// },
{ :string=>'Sedo', :regexp=>/sedoparking\.com\/frmpark\// },

# Bodis
{ :string=>'Bodis', :regexp=>/parking\.bodiscdn\.com/ },

# ParkingCrew / Team Internet
{ :string=>'ParkingCrew', :regexp=>/<script[^>]+src=["'][^"']*(?:c|js)\.parkingcrew\.net\// },
{ :string=>'ParkingCrew', :regexp=>/<script[^>]+src=["'][^"']*i\.cdnpark\.com\// },

# Above.com
{ :string=>'Above.com', :regexp=>/<script[^>]+src=["']https?:\/\/assets\.abovedomains\.com\// },

# Dan.com
{ :string=>'Dan.com', :regexp=>/<script[^>]+src=["'][^"']*cdn[0-3]\.dan\.com\// },

# Afternic
{ :string=>'Afternic', :search=>"headers[location]", :regexp=>/afternic\.com\/forsale\//i },

# HugeDomains / BuyDomains
{ :string=>'HugeDomains', :search=>"headers[location]", :regexp=>/hugedomains\.com\/domain_profile\.cfm\?d=/i },
{ :string=>'BuyDomains', :search=>"headers[location]", :regexp=>/buydomains\.com\/lander\//i },

# GoDaddy (current lander)
{ :string=>'GoDaddy.com', :regexp=>/img1\.wsimg\.com\/parking-lander\// },
{ :string=>'GoDaddy.com', :regexp=>/window\.LANDER_SYSTEM\s*=\s*["']PW["']/ },

# Lander stub
# The whole response is a script that sends the browser to /lander. It does
# not name the network: in a sample from December 2026 it was served for
# domains parked with GoDaddy, Afternic, Dan.com, Bodis and Above.com.
{ :string=>'Lander redirect', :regexp=>/\A\s*<!DOCTYPE html><html><head><script>window\.onload=function\(\)\{window\.location\.href="\/lander"\}<\/script><\/head><\/html>\s*\z/ },

# Namecheap
{ :string=>'Namecheap', :regexp=>/<script[^>]+src=["'][^"']*lander\.parity\.domains\// },

# GoDaddy.com
{ :text=>'<img src="http://images-pw.secureserver.net/images/log_gd_3.gif" usemap="#lmap" border="0" alt="This web page is parked FREE, courtesy of GoDaddy.com" ></a></div>', :string=>'GoDaddy.com' },
{ :text=>"<script language='javascript' src='https://a12.alphagodaddy.com/hosting_ads/gd01.js'></script>", :string=>'GoDaddy.com' },

# Servlet.com
{ :text=>'<title>This Domain is Parked at Servlet.com</title>', :string=>'Servlet.com' },
{ :text=>"document.write('<a href=\"mailto:info' + '@' + 'servlet.com\">' + 'contact us</a>');", :string=>"Servlet.com" },

# Dreamhost.com
{ :text=>'<title>Domain Temporarily Parked with Dreamhost.com!</title>', :string=>'Dreamhost.com' },

# eHost.co.za
{ :text=>'<title>This domain is parked with eHost.co.za</title>', :string=>"eHost.co.za" },

# WebOlli.com
{ :text=>'<title>This domain is currently parked at WebOlli Hosting Solutions - www.WebOlli.com</title>', :string=>"WebOlli.com" },

# Sitelutions.com
{ :text=>'<div class="parkblurb">This domain is parked for free at Sitelutions.  The domain name <b>', :string=>'Sitelutions.com' },

# Domainmasters.co.ke
{ :text=>"<title>This Domain is Parked at Domainmasters.co.ke</title>", :string=>"Domainmasters.co.ke" },

# The Good Geeks.com
{ :text=>'<title>This domain is parked by The Good Geeks / Geek Media</title>', :string=>'The Good Geeks.com' },

# IberSoluciones.com
{ :text=>'<title>This domain is parked by IberSoluciones.com</title>', :string=>'IberSoluciones.com' },

# Enlighten Hosting.com
{ :text=>'<title>Enlighten Hosting - This domain is currently parked</title>', :string=>'Enlighten Hosting.com' },
{ :text=>'<a href="http://www.enlightenhosting.com/services/domain/freeparking.aspx">Parking your domain</a> is a free service provided by <a href="http://www.enlightenhosting.com/">Enlighten Hosting</a>.</p>', :string=>'Enlighten Hosting.com' },

# Omega Point Design.com
{ :text=>'<img src="http://www.omegapointdesign.com/domain_parked.jpg" alt="This domain is parked" border="0" /></div>', :string=>'Omega Point Design.com' },

# config.com
{ :text=>'<TITLE>This domain is parked at config.com Internet services provider - commercial and consumer Internet services </TITLE>', :string=>'config.com' },

# Dot Com Today.com
{ :text=>'<title>This Domain is Parked at Dot Com Today</title>', :string=>'Dot Com Today.com' },

# Web.com
{ :text=>'<title>This domain is parked for free with web.com</title>', :string=>'Web.com' },

]

end

