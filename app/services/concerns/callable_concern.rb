# frozen_string_literal: true

module CallableConcern
  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def call(...) = new(...).call
  end
end
