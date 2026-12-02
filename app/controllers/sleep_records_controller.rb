class SleepRecordsController < ApplicationController
  def new
    @sleep_record = SleepRecord.new(sleep_date: Date.current)
  end

  def create
    @sleep_record = SleepRecord.new(sleep_record_params)

    if @sleep_record.save
      redirect_to root_path, notice: "睡眠記録を登録しました。", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def sleep_record_params
    params.expect(sleep_record: %i[sleep_date slept_at woke_at morning_sleepiness daytime_sleepiness notes])
  end
end
