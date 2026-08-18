# Invoice PDFs (see InvoicePdf) only ever render plain ASCII text (product
# titles, "Rs." amounts), so Prawn's built-in AFM fonts are sufficient —
# silence the informational warning about their limited Unicode support.
Prawn::Fonts::AFM.hide_m17n_warning = true
