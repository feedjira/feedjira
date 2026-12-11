# frozen_string_literal: true

module Feedjira
  module Parser
    # A news story linked from a Google Trends RSS entry (<ht:news_item>).
    class GoogleTrendsNewsItem
      include ::SAXMachine

      element :"ht:news_item_title", as: :title
      element :"ht:news_item_snippet", as: :snippet
      element :"ht:news_item_url", as: :url
      element :"ht:news_item_picture", as: :picture
      element :"ht:news_item_source", as: :source
    end
  end
end
