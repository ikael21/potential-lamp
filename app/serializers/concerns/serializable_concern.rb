# frozen_string_literal: true

module SerializableConcern
  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def call(...) = new(...).serialize
  end
end
