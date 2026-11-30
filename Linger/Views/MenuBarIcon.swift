import LingerCore
import SwiftUI

struct MenuBarIcon: View {
    let model: AppModel

    var body: some View {
        Image(PanelCopy.menuBarImage(model.status))
            .accessibilityLabel("Linger")
    }
}
