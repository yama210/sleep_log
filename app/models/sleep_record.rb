class SleepRecord < ApplicationRecord
  SLEEPINESS_LEVELS = 1..5

  validates :sleep_date, :slept_at, :woke_at, presence: true
  validates :woke_at, comparison: { greater_than: :slept_at, message: "は就寝日時より後にしてください" }, if: -> { slept_at.present? && woke_at.present? }
  validates :morning_sleepiness, :daytime_sleepiness,
    numericality: { only_integer: true, in: SLEEPINESS_LEVELS, message: "は1〜5の整数を選んでください" }
  validates :notes, length: { maximum: 2000, message: "は2000文字以内で入力してください" }
end
