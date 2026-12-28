# frozen_string_literal: true

module Feedjira
  module Parser
    # Details of the feed an Atom entry was copied from. Its title, id, links
    # and categories describe that feed, not the entry.
    # Source: https://www.rfc-editor.org/rfc/rfc4287#section-4.2.11
    class AtomSource
      include ::SAXMachine

      element :name, as: :author
    end
  end
end
