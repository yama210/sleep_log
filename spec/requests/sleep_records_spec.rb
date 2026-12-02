require "rails_helper"

RSpec.describe "Sleep records", type: :request do
  let(:record_attributes) do
    {
      sleep_date: "2026-12-01",
      slept_at: "2026-11-30T23:30",
      woke_at: "2026-12-01T07:00",
      morning_sleepiness: "2",
      daytime_sleepiness: "3",
      notes: "午後にコーヒーを飲んだ"
    }
  end

  it "registers a sleep record spanning midnight in Japan time" do
    get new_sleep_record_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.at_css("form")["action"]).to eq(sleep_records_path)

    expect do
      post sleep_records_path, params: { sleep_record: record_attributes }
    end.to change(SleepRecord, :count).by(1)

    expect(SleepRecord.last).to have_attributes(
      sleep_date: Date.new(2026, 12, 1),
      slept_at: Time.utc(2026, 11, 30, 14, 30),
      woke_at: Time.utc(2026, 11, 30, 22),
      morning_sleepiness: 2,
      daytime_sleepiness: 3,
      notes: record_attributes[:notes]
    )
    expect(response).to have_http_status(:see_other)
    expect(response).to redirect_to(root_path)

    follow_redirect!
    expect(response.parsed_body.at_css("[role=status]").text).to eq("睡眠記録を登録しました。")
    expect(response.parsed_body.css("tbody tr td").map(&:text)).to eq(
      [ "2026-12-01", "2026-11-30 23:30", "2026-12-01 07:00", "2", "3", record_attributes[:notes] ]
    )
  end

  it "lists records by newest record date first" do
    SleepRecord.create!(record_attributes)
    SleepRecord.create!(record_attributes.merge(sleep_date: "2026-11-30"))

    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("tbody tr td:first-child").map(&:text)).to eq([ "2026-12-01", "2026-11-30" ])
  end

  it "rejects a backwards sleep interval and an out-of-range sleepiness rating" do
    expect do
      post sleep_records_path, params: {
        sleep_record: record_attributes.merge(woke_at: "2026-11-30T22:00", daytime_sleepiness: "6")
      }
    end.not_to change(SleepRecord, :count)

    expect(response).to have_http_status(422)
    expect(response.parsed_body.css("[role=alert] li").map(&:text)).to contain_exactly(
      "起床日時は就寝日時より後にしてください",
      "日中の眠気は1〜5の整数を選んでください"
    )
    expect(response.parsed_body.at_css("textarea").text).to include(record_attributes[:notes])
  end
end
