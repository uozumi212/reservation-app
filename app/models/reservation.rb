class Reservation < ApplicationRecord
  belongs_to :user
  belongs_to :room

  validates :guest_count, presence: true, numericality: { greater_than_or_equal_to: 1 }
  validates :checkin_at, presence: true
  validates :checkout_at, presence: true

  validate :checkin_at_must_be_today_or_later
  validate :checkout_at_must_be_after_checkin_at

  private

  # 予約のバリデーション
  def checkin_at_must_be_today_or_later
    if checkin_at < Date.current
      errors.add(:checkin_at, "は本日以降の日付を選択してください")
    end
  end

  def checkout_at_must_be_after_checkin_at
    if checkout_at < checkin_at
      errors.add(:checkout_at, "はチェックイン日以降の日付を選択してください")
    end
  end
end
