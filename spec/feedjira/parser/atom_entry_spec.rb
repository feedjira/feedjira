# frozen_string_literal: true

require "spec_helper"

describe Feedjira::Parser::AtomEntry do
  before do
    # I don't really like doing it this way because these unit test should only
    # rely on AtomEntry, but this is actually how it should work. You would
    # never just pass entry xml straight to the AtomEnry
    @entry = Feedjira::Parser::Atom.parse(sample_atom_feed).entries.first
  end

  it "parses the title" do
    title = "AWS Job: Architect & Designer Position in Turkey"
    expect(@entry.title).to eq title
  end

  it "parses the url" do
    expect(@entry.url).to eq "http://aws.typepad.com/aws/2009/01/aws-job-architect-designer-position-in-turkey.html"
  end

  it "parses the url even when" do
    xml = load_sample("atom_with_link_tag_for_url_unmarked.xml")
    entries = Feedjira::Parser::Atom.parse(xml).entries
    expect(entries.first.url).to eq "http://www.innoq.com/blog/phaus/2009/07/ja.html"
  end

  it "parses the author" do
    expect(@entry.author).to eq "AWS Editor"
  end

  it "parses the content" do
    expect(@entry.content).to eq sample_atom_entry_content
  end

  it "provides a summary" do
    summary = "Late last year an entrepreneur from Turkey visited me at Amazon HQ in Seattle. We talked about his plans to use AWS as part of his new social video portal startup. I won't spill any beans before he's ready to..."
    expect(@entry.summary).to eq summary
  end

  it "parses the published date" do
    published = Feedjira::Util::ParseTime.call "Fri Jan 16 18:21:00 UTC 2009"
    expect(@entry.published).to eq published
  end

  it "parses the categories" do
    expect(@entry.categories).to eq %w[Turkey Seattle]
  end

  it "parses the updated date" do
    updated = Feedjira::Util::ParseTime.call "Fri Jan 16 18:21:00 UTC 2009"
    expect(@entry.updated).to eq updated
  end

  it "parses the id" do
    expect(@entry.id).to eq "tag:typepad.com,2003:post-61484736"
  end

  it "supports each" do
    expect(@entry).to respond_to :each
  end

  it "is able to list out all fields with each" do
    all_fields = []
    title_value = ""

    @entry.each do |field, value|
      all_fields << field
      title_value = value if field == "title"
    end

    expect(title_value).to eq "AWS Job: Architect & Designer Position in Turkey"

    expected_fields = %w[
      author
      categories
      content
      entry_id
      links
      published
      summary
      title
      title_type
      updated
      url
    ]
    expect(all_fields.sort).to eq expected_fields
  end

  it "supports checking if a field exists in the entry" do
    expect(@entry).to include "author"
    expect(@entry).to include "title"
  end

  it "allows access to fields with hash syntax" do
    title = "AWS Job: Architect & Designer Position in Turkey"
    expect(@entry["title"]).to eq title
    expect(@entry["author"]).to eq "AWS Editor"
  end

  it "allows setting field values with hash syntax" do
    @entry["title"] = "Foobar"
    expect(@entry.title).to eq "Foobar"
  end

  context "when the entry has a source" do
    def parse_entry(author: "")
      xml = <<~XML
        <feed xmlns="http://www.w3.org/2005/Atom">
          <title>Shared articles</title>
          <entry>
            <content type="xhtml">
              <div xmlns="http://www.w3.org/1999/xhtml"><video><source src="first.mp4"/></video></div>
            </content>
            <source>
              <id>https://blog.example.org/</id>
              <title>Example Blog</title>
              <link href="https://blog.example.org/" rel="alternate" type="text/html"/>
              <category term="Everything"/>
              <author><name>Blog Author</name></author>
              <updated>2026-12-20T10:00:00Z</updated>
            </source>
            <id>https://blog.example.org/?p=1</id>
            <title type="html">First post</title>
            <link href="https://blog.example.org/first-post"/>
            <category term="News"/>
            #{author}
            <updated>2026-12-01T10:00:00Z</updated>
          </entry>
        </feed>
      XML

      Feedjira.parse(xml).entries.first
    end

    it "does not take values of the source for the entry" do
      entry = parse_entry(author: "<author><name>Entry Author</name></author>")

      expect(entry.title).to eq "First post"
      expect(entry.id).to eq "https://blog.example.org/?p=1"
      expect(entry.url).to eq "https://blog.example.org/first-post"
      expect(entry.links).to eq ["https://blog.example.org/first-post"]
      expect(entry.categories).to eq ["News"]
      expect(entry.author).to eq "Entry Author"
      expect(entry.updated).to eq Time.utc(2026, 12, 1, 10)
    end

    it "uses the author of the source when the entry has none" do
      expect(parse_entry.author).to eq "Blog Author"
    end
  end

  it "returns no author when there is neither an author nor a source" do
    xml = load_sample("atom_simple_single_entry.xml")
    expect(Feedjira.parse(xml).entries.first.author).to be_nil
  end
end
