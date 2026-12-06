class CreateSleepRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :sleep_records do |t|
      t.date :sleep_date, null: false
      t.datetime :slept_at, null: false
      t.datetime :woke_at, null: false
      t.integer :morning_sleepiness, null: false
      t.integer :daytime_sleepiness, null: false
      t.text :notes

      t.timestamps
    end
  end
end
