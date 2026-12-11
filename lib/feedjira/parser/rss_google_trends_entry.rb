# frozen_string_literal: true

module Feedjira
  module Parser
    # Parser for dealing with Google Trends RSS feed entries.
    class RSSGoogleTrendsEntry
      include ::SAXMachine
      include ::Feedjira::FeedEntryUtilities
      include ::Feedjira::RSSEntryUtilities

      element :"ht:approx_traffic", as: :approx_traffic
      element :"ht:picture", as: :picture
      element :"ht:picture_source", as: :picture_source
      elements :"ht:news_item", as: :news_items, class: ::Feedjira::Parser::GoogleTrendsNewsItem

      # Google Trends items have no <guid>, and every item links to the feed
      # itself, so build an id from the search term and when it started
      # trending.
      def entry_id
        super || ("#{title}|#{published.utc.iso8601}" if title && published)
      end

      # Falls back to <ht:picture> when there is no standard image tag.
      def image
        @image || picture
      end
    end
  end
end
