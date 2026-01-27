class Expense < ApplicationRecord
  belongs_to :user

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :description, presence: true, length: { minimum: 2, maximum: 255 }
  validates :category, presence: true
  validates :date, presence: true

  CATEGORIES = %w[food transport entertainment utilities shopping health other].freeze

  validates :category, inclusion: { in: CATEGORIES, message: "%{value} is not a valid category" }
  scope :by_category, ->(category) {where(category: category) if category.present? }
  scope :by_date_range, ->(start_date, end_date) { where(date: start_date..end_date) if start_date && end_date }
  scope :recent, -> { order(date: :desc, created_at: :desc) }

  def self.total_amount
    sum(:amount)
  end
end
