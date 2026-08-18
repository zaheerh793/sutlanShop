# Builds a downloadable PDF invoice/receipt for an order. Uses Prawn (pure
# Ruby, no system binary) rather than a wkhtmltopdf/wicked_pdf-style HTML-to-PDF
# converter — those need a native binary on the host, the same class of
# dependency that made ActiveStorage image variants fail without libvips.
class InvoicePdf
  def initialize(order)
    @order = order
  end

  def render
    Prawn::Document.new(page_size: "A4", margin: 50) do |pdf|
      header(pdf)
      addresses(pdf)
      items_table(pdf)
      totals(pdf)
      footer(pdf)
    end.render
  end

  private

  def header(pdf)
    pdf.text "Linen & Clay", size: 22, style: :bold
    pdf.move_down 2
    pdf.text "Invoice", size: 13, color: "746E63"
    pdf.move_down 12

    pdf.text "Order Number: #{@order.order_number}", size: 10
    pdf.text "Date: #{@order.created_at.strftime('%B %-d, %Y')}", size: 10
    pdf.text "Billed to: #{@order.email_for_receipt}", size: 10
    pdf.move_down 16
  end

  def addresses(pdf)
    pdf.text "Shipping Address", size: 11, style: :bold
    @order.shipping_address.to_lines.each { |line| pdf.text line, size: 10 }
    pdf.move_down 16
  end

  def items_table(pdf)
    rows = [["Item", "Qty", "Unit Price", "Total"]]
    @order.order_items.each do |item|
      rows << [
        [item.product_title, item.variant_description].compact_blank.join(" - "),
        item.quantity.to_s,
        money(item.unit_price),
        money(item.total)
      ]
    end

    pdf.table(rows, header: true, width: pdf.bounds.width,
      cell_style: { size: 10, padding: 6 }) do |table|
      table.row(0).font_style = :bold
      table.row(0).background_color = "F2EFE9"
      table.columns(1..3).align = :right
    end
    pdf.move_down 16
  end

  def totals(pdf)
    lines = [["Subtotal", money(@order.subtotal)]]
    lines << ["Shipping", @order.shipping_amount.zero? ? "Free" : money(@order.shipping_amount)]
    if @order.discount_amount.positive?
      label = @order.coupon_code.present? ? "Discount (#{@order.coupon_code})" : "Discount"
      lines << [label, "-#{money(@order.discount_amount)}"]
    end

    pdf.table(lines, width: 250, position: :right, cell_style: { size: 10, borders: [], padding: [2, 6] }) do |table|
      table.columns(1).align = :right
    end

    pdf.move_down 4
    pdf.table([["Total", money(@order.total_amount)]], width: 250, position: :right,
      cell_style: { size: 12, borders: [:top], padding: [6, 6] }) do |table|
      table.row(0).font_style = :bold
      table.columns(1).align = :right
    end
    pdf.move_down 16
  end

  def footer(pdf)
    pdf.text "Payment Method: #{payment_method_label}", size: 10
    pdf.text "Payment Status: #{@order.payment_status.titleize}", size: 10
    pdf.move_down 20
    pdf.text "Thank you for shopping with Linen & Clay.", size: 9, color: "746E63"
  end

  def money(amount)
    ActiveSupport::NumberHelper.number_to_currency(amount, unit: "Rs. ", precision: 0)
  end

  def payment_method_label
    if @order.cash_on_delivery?
      "Cash on Delivery"
    elsif @order.jazzcash?
      "JazzCash"
    else
      "EasyPaisa"
    end
  end
end
