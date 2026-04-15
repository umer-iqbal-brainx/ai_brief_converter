class Clarification < ApplicationRecord
  belongs_to :brief

  enum status: { pending: 'pending', answered: 'answered' }, _prefix: true

  scope :pending, -> { where(status: :pending) }
  scope :answered, -> { where(status: :answered) }
end
