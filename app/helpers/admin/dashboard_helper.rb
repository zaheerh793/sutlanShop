module Admin::DashboardHelper
  # Line/area chart geometry for a {date:, value:} series, scaled to a viewBox
  # of width x height. Values are the shared "job" (magnitude over time), so a
  # single hue is used throughout — no categorical palette needed here.
  def area_chart_geometry(series, width:, height:, value_format: :money)
    return { points: [], line_path: "", area_path: "" } if series.empty?

    max = [series.map { |p| p[:value] }.max.to_f, 1.0].max
    step = series.size > 1 ? width.to_f / (series.size - 1) : 0

    points = series.each_with_index.map do |point, i|
      {
        x: (i * step).round(2),
        y: (height - (point[:value] / max * height)).round(2),
        label: point[:date].strftime("%b %-d"),
        display: value_format == :money ? money(point[:value]) : point[:value].to_s
      }
    end

    line_path = points.each_with_index.map { |p, i| "#{i.zero? ? "M" : "L"}#{p[:x]},#{p[:y]}" }.join(" ")
    area_path = "#{line_path} L#{points.last[:x]},#{height} L#{points.first[:x]},#{height} Z"

    { points: points, line_path: line_path, area_path: area_path }
  end

  # Bar chart geometry for the same kind of series.
  def bar_chart_geometry(series, width:, height:, gap: 3, value_format: :number)
    return { bars: [] } if series.empty?

    max = [series.map { |p| p[:value] }.max.to_f, 1.0].max
    slot = width.to_f / series.size
    bar_width = [slot - gap, 1].max

    bars = series.each_with_index.map do |point, i|
      bar_height = (point[:value] / max * height).round(2)
      {
        x: (i * slot).round(2),
        y: (height - bar_height).round(2),
        width: bar_width.round(2),
        height: bar_height,
        center_x: (i * slot + bar_width / 2).round(2),
        label: point[:date].strftime("%b %-d"),
        display: value_format == :money ? money(point[:value]) : point[:value].to_s
      }
    end

    { bars: bars }
  end
end
