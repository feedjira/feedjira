# frozen_string_literal: true

module Feedjira
  module Parser
    # Parser for dealing with Google Trends RSS feeds.
    # Example: https://trends.google.com/trending/rss?geo=US
    class RSSGoogleTrends
      include ::SAXMachine
      include ::Feedjira::FeedUtilities

      element :title
      element :description
      element :link, as: :url
      element :lastBuildDate, as: :last_built
      elements :"atom:link", as: :hubs, value: :href, with: { rel: "hub" }
      elements :item, as: :entries, class: ::Feedjira::Parser::RSSGoogleTrendsEntry

      attr_accessor :feed_url

      # Whether the xml is an RSS feed that declares a Google Trends namespace.
      # Matches the current one (https://trends.google.com/trending/rss) and
      # the older one (https://trends.google.com/trends/trendingsearches/daily).
      def self.able_to_parse?(xml)
        xml.include?("<rss") &&
          %r{xmlns:ht\s*=\s*["']https://trends\.google\.com/trend}.match?(xml)
      end
    end
  end
end
