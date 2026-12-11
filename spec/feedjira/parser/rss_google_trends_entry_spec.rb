# frozen_string_literal: true

require "spec_helper"

describe ::Feedjira::Parser::RSSGoogleTrendsEntry do
  let(:entry) do
    ::Feedjira::Parser::RSSGoogleTrends.parse(sample_google_trends_rss_feed).entries.first
  end

  it "parses the title" do
    expect(entry.title).to(eq("ryan reynolds"))
  end

  it "parses the published date" do
    published = ::Feedjira::Util::ParseTime.call("Fri, 11 Dec 2026 10:00:00 -0800")
    expect(entry.published).to(eq(published))
  end

  it "builds the entry id from the title and published date" do
    expect(entry.entry_id).to(eq("ryan reynolds|2026-12-11T18:00:00Z"))
    expect(entry.id).to(eq(entry.entry_id))
  end

  it "uses the guid as the entry id when present" do
    xml = sample_google_trends_rss_feed.sub(
      "<title>ryan reynolds</title>",
      "<title>ryan reynolds</title><guid>trend-123</guid>"
    )
    entry = ::Feedjira::Parser::RSSGoogleTrends.parse(xml).entries.first

    expect(entry.entry_id).to(eq("trend-123"))
  end

  it "has no entry id when the title is missing" do
    xml = sample_google_trends_rss_feed.sub("<title>ryan reynolds</title>", "")
    entry = ::Feedjira::Parser::RSSGoogleTrends.parse(xml).entries.first

    expect(entry.entry_id).to(be_nil)
  end

  it "parses the approximate traffic" do
    expect(entry.approx_traffic).to(eq("500+"))
  end

  it "parses the picture" do
    expect(entry.picture).to(start_with("https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS3vxj6"))
  end

  it "uses the picture as the image" do
    expect(entry.image).to(eq(entry.picture))
  end

  it "parses the picture source" do
    expect(entry.picture_source).to(eq("People.com"))
  end

  it "parses the news items" do
    expect(entry.news_items.size).to(eq(3))

    news_item = entry.news_items.first
    expect(news_item.title).to(start_with("Hugh Jackman and Ryan Reynolds"))
    expect(news_item.url).to(eq("https://people.com/hugh-jackman-ryan-reynolds-show-off-superhero-physiques-shirtless-beach-australia-12364421"))
    expect(news_item.picture).to(start_with("https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS3vxj6"))
    expect(news_item.source).to(eq("People.com"))
  end
end
