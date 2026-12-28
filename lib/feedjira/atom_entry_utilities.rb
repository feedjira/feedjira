# frozen_string_literal: true

module Feedjira
  module AtomEntryUtilities
    def self.included(mod)
      mod.class_exec do
        element :title, as: :raw_title, with: { type: "html" }
        element :title, as: :raw_title, with: { type: "xhtml" }
        element :title, as: :raw_title, with: { type: "xml" }
        element :title, as: :title, with: { type: "text" }
        element :title, as: :title, with: { type: nil }
        element :title, as: :title_type, value: :type

        element :name, as: :author
        element :content
        element :summary
        element :enclosure, as: :image, value: :href

        element :published
        element :id, as: :entry_id
        element :created, as: :published
        element :issued, as: :published
        element :updated
        element :modified, as: :updated

        elements :category, as: :categories, value: :term

        element :link, as: :url, value: :href, with: {
          type: "text/html",
          rel: "alternate"
        }

        elements :link, as: :links, value: :href
      end

      add_source(mod)
    end

    # Parses the source of an entry on its own, so that its title, id, links and
    # categories are not taken for those of the entry. XHTML content can have
    # <source> elements too (in <video>), so there can be more than one.
    def self.add_source(mod)
      mod.class_exec do
        elements :source, as: :sources, class: Feedjira::Parser::AtomSource
        private :sources
      end
    end
    private_class_method :add_source

    def title
      @title ||=
        case @raw_title
        when String
          Loofah.fragment(@raw_title).xpath("normalize-space(.)")
        else
          @title
        end
    end

    def url
      @url ||= links.first
    end

    # An entry without an author has the author of its source.
    def author
      @author ||= sources.filter_map(&:author).first
    end
  end
end
