import SwiftUI

struct PrinterGridView: View {
    let printers: [Printer]
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        HStack {
            Spacer(minLength: 0)
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(printers) { printer in
                    PrinterCardView(printer: printer)
                }
            }
            .frame(maxWidth: 500)  // ← ограничиваем максимальную ширину
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }
}
