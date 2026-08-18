module ApplicationHelper
  ICONS = {
    home: '<path d="M4 11.5L12 4l8 7.5"/><path d="M6 10v10h12V10"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/>',
    bag: '<path d="M6 9V7a6 6 0 0 1 12 0v2"/><path d="M4.5 9h15l1 12.5a1 1 0 0 1-1 1.5H4.5a1 1 0 0 1-1-1.5Z"/>',
    heart: '<path d="M12 20.5s-7.5-4.7-10-9.3C.5 7.8 2 4 5.6 4c2.1 0 3.6 1.2 4.4 2.4C10.8 5.2 12.3 4 14.4 4 18 4 19.5 7.8 18 11.2c-2.5 4.6-10 9.3-10 9.3Z"/>',
    heart_filled: '<path d="M12 20.5s-7.5-4.7-10-9.3C.5 7.8 2 4 5.6 4c2.1 0 3.6 1.2 4.4 2.4C10.8 5.2 12.3 4 14.4 4 18 4 19.5 7.8 18 11.2c-2.5 4.6-10 9.3-10 9.3Z" fill="currentColor"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-6.5 8-6.5s8 2.5 8 6.5"/>',
    menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
    close: '<path d="M6 6l12 12M18 6L6 18"/>',
    chevron_down: '<path d="M6 9l6 6 6-6"/>',
    chevron_right: '<path d="M9 6l6 6-6 6"/>',
    star: '<path d="M12 3.5l2.6 5.5 6 .8-4.3 4.2 1 6-5.3-2.9-5.3 2.9 1-6-4.3-4.2 6-.8Z"/>',
    star_filled: '<path d="M12 3.5l2.6 5.5 6 .8-4.3 4.2 1 6-5.3-2.9-5.3 2.9 1-6-4.3-4.2 6-.8Z" fill="currentColor"/>',
    sun: '<circle cx="12" cy="12" r="4.5"/><path d="M12 2.5v2.5M12 19v2.5M4.5 12H2M22 12h-2.5M5.6 5.6l1.8 1.8M16.6 16.6l1.8 1.8M5.6 18.4l1.8-1.8M16.6 7.4l1.8-1.8"/>',
    moon: '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5Z"/>',
    play: '<path d="M8 5.5v13l11-6.5Z" fill="currentColor"/>',
    arrow_right: '<path d="M4 12h16M14 6l6 6-6 6"/>',
    check: '<path d="M5 12.5l4.5 4.5L19 7"/>',
    lock: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
    truck: '<rect x="2" y="8" width="13" height="9" rx="1.5"/><path d="M15 11h3.5L21 14v3h-6z"/><circle cx="6.5" cy="19" r="1.6"/><circle cx="17" cy="19" r="1.6"/>',
    trash: '<path d="M5 7h14M9 7V5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v2m-9 0 1 13a1 1 0 0 0 1 1h6a1 1 0 0 0 1-1l1-13"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    minus: '<path d="M5 12h14"/>',
    map_pin: '<path d="M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.3"/>',
    shield: '<path d="M12 3.5 5 6v5.5c0 4.5 3 7.3 7 9 4-1.7 7-4.5 7-9V6l-7-2.5Z"/>',
    package: '<path d="M3.5 8.5 12 4l8.5 4.5V16L12 20.5 3.5 16Z"/><path d="M3.5 8.5 12 13l8.5-4.5M12 13v7.5"/>',
    cash: '<rect x="2.5" y="6.5" width="19" height="11" rx="2"/><circle cx="12" cy="12" r="3"/><path d="M6 9v0M18 15v0"/>',
    grid: '<rect x="3" y="3" width="8" height="8" rx="1.5"/><rect x="13" y="3" width="8" height="8" rx="1.5"/><rect x="3" y="13" width="8" height="8" rx="1.5"/><rect x="13" y="13" width="8" height="8" rx="1.5"/>',
    gauge: '<path d="M4 15a8 8 0 1 1 16 0"/><path d="M12 15l4-5"/><circle cx="12" cy="15" r="1.2" fill="currentColor"/>',
    tag: '<path d="M11.5 3.5H5a1.5 1.5 0 0 0-1.5 1.5v6.5a1.5 1.5 0 0 0 .44 1.06l8 8a1.5 1.5 0 0 0 2.12 0l6.5-6.5a1.5 1.5 0 0 0 0-2.12l-8-8a1.5 1.5 0 0 0-1.06-.44Z"/><circle cx="8" cy="8" r="1.3" fill="currentColor"/>',
    settings: '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .34 1.87l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.7 1.7 0 0 0-1.87-.34 1.7 1.7 0 0 0-1.04 1.56V21a2 2 0 1 1-4 0v-.09A1.7 1.7 0 0 0 9 19.35a1.7 1.7 0 0 0-1.87.34l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.7 1.7 0 0 0 .34-1.87 1.7 1.7 0 0 0-1.56-1.04H3a2 2 0 1 1 0-4h.09A1.7 1.7 0 0 0 4.65 9a1.7 1.7 0 0 0-.34-1.87l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.7 1.7 0 0 0 1.87.34H9.1A1.7 1.7 0 0 0 10.13 3H10a2 2 0 1 1 4 0v.09a1.7 1.7 0 0 0 1.04 1.56 1.7 1.7 0 0 0 1.87-.34l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.7 1.7 0 0 0-.34 1.87V9a1.7 1.7 0 0 0 1.56 1.04H21a2 2 0 1 1 0 4h-.09a1.7 1.7 0 0 0-1.56 1.04Z"/>',
    mail: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>',
    ruler: '<path d="M3 16 16 3l5 5-13 13Zm3-10 2 2m2-6 2 2m2-6 2 2M6.5 12.5l2 2m2-6 2 2"/>',
    alert_circle: '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5"/><circle cx="12" cy="16.2" r="0.75" fill="currentColor" stroke="none"/>',
    zoom_in: '<circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/><path d="M11 8v6M8 11h6"/>',
    log_out: '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="M16 17l5-5-5-5"/><path d="M21 12H9"/>',
    zap: '<path d="M13 2 4 14h6l-1 8 9-12h-6l1-8Z" fill="currentColor" stroke="none"/>',
    trending_up: '<path d="M3 17l6-6 4 4 8-8"/><path d="M15 7h6v6"/>'
  }.freeze

  BEDDING_DIMENSIONS = {
    "twin" => { label: "Twin", inches: "39 × 75 in", cm: "99 × 191 cm" },
    "twin_xl" => { label: "Twin XL", inches: "39 × 80 in", cm: "99 × 203 cm" },
    "full" => { label: "Full / Double", inches: "54 × 75 in", cm: "137 × 191 cm" },
    "queen" => { label: "Queen", inches: "60 × 80 in", cm: "152 × 203 cm" },
    "king" => { label: "King", inches: "76 × 80 in", cm: "193 × 203 cm" },
    "california_king" => { label: "California King", inches: "72 × 84 in", cm: "183 × 213 cm" }
  }.freeze

  def bedding_dimensions_for(sizes)
    BEDDING_DIMENSIONS.slice(*sizes)
  end

  def money(amount)
    number_to_currency(amount, unit: "Rs. ", precision: 0)
  end

  def payment_method_label(order)
    order.cash_on_delivery? ? "Cash on Delivery" : order.jazzcash? ? "JazzCash" : "EasyPaisa"
  end

  def icon(name, css_class: "size-5", **attrs)
    body = ICONS.fetch(name.to_sym) { raise ArgumentError, "Unknown icon: #{name}" }
    svg_attrs = {
      class: css_class, viewBox: "0 0 24 24", fill: "none", stroke: "currentColor",
      "stroke-width": 1.6, "stroke-linecap": "round", "stroke-linejoin": "round",
      "aria-hidden": "true", role: "presentation"
    }.merge(attrs)

    attr_string = svg_attrs.map { |k, v| %(#{k}="#{v}") }.join(" ")
    raw(%(<svg #{attr_string}>#{body}</svg>))
  end
end
