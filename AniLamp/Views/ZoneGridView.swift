import SwiftUI

struct ZoneGridView: View {
    let grid: [[Int]]
    
    var body: some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 4) {
            ForEach(Array(DepthRow.allCases.reversed()), id: \.self) { row in
                GridRow {
                    ForEach(Column.allCases, id: \.self) { col in
                        let count = grid[row.rawValue][col.rawValue]
                        
                        Text("\(count)")
                            .frame(width: 40, height: 40)
                            .background(count > 0 ? Color.green.opacity(0.6) : Color.gray.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
        }
    }
}

#Preview {
    ZoneGridView(grid: [[1,0,0],[0,2,0],[0,0,1]])
}
