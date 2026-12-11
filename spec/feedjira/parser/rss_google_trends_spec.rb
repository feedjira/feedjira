# frozen_string_literal: true

require "spec_helper"

describe ::Feedjira::Parser::RSSGoogleTrends do
  describe ".able_to_parse?" do
    it "returns true for a Google Trends feed" do
      expect(described_class).to(be_able_to_parse(sample_google_trends_rss_feed))
    end

    it "returns true for a feed with the older Google Trends namespace" do
      xml = <<~XML
        <rss xmlns:ht='https://trends.google.com/trends/trendingsearches/daily' version='2.0'>
        </rss>
      XML

      expect(described_class).to(be_able_to_parse(xml))
    end

    it "returns false for a regular RSS feed" do
      expect(described_class).not_to(be_able_to_parse(sample_rss_feed))
    end

    it "returns false for an Atom feed" do
      expect(described_class).not_to(be_able_to_parse(sample_atom_feed))
    end
  end

  describe "parsing" do
    let(:feed) { described_class.parse(sample_google_trends_rss_feed) }

    it "parses the title" do
      expect(feed.title).to(eq("Daily Search Trends"))
    end

    it "parses the description" do
      expect(feed.description).to(eq("Recent searches"))
    end

    it "parses the url" do
      expect(feed.url).to(eq("https://trends.google.com/trending/rss?geo=US"))
    end

    it "parses entries" do
      expect(feed.entries.size).to(eq(2))
    end
  end
end
