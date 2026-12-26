import SwiftUI
import MarkdownUI
import StrandDesign

/// The MarkdownUI theme for Coach replies.
///
/// LLM chat replies (OpenAI / Anthropic / Gemini) arrive as GitHub-flavored
/// Markdown — overwhelmingly bold, bullet/numbered lists, `###` headings, and the
/// occasional table for a weekly plan. This theme renders that set in the Strand
/// look, sized for a chat bubble: headings are capped near body size (a `#` must
/// not shout inside a 560pt bubble), and tables get hairline borders.
extension Theme {
    @MainActor static let strand = Theme()
        // Base body text — mirrors StrandFont.body (15 / regular).
        .text {
            ForegroundColor(StrandPalette.textPrimary)
            FontSize(15)
        }
        .strong {
            FontWeight(.semibold)
        }
        .emphasis {
            FontStyle(.italic)
        }
        .code {
            FontFamilyVariant(.monospaced)
            FontSize(.em(0.88))
            ForegroundColor(StrandPalette.accentHover)
            BackgroundColor(StrandPalette.surfaceInset)
        }
        .link {
            ForegroundColor(StrandPalette.accent)
        }
        // Headings: h1/h2 land at headline (17 / semibold), h3 just above body,
        // h4–h6 as overline-ish small caps labels.
        .heading1 { CoachHeading(configuration: $0, top: 14, bottom: 6, size: 17, color: StrandPalette.textPrimary) }
        .heading2 { CoachHeading(configuration: $0, top: 14, bottom: 6, size: 17, color: StrandPalette.textPrimary) }
        .heading3 { CoachHeading(configuration: $0, top: 12, bottom: 4, size: 16, color: StrandPalette.textPrimary) }
        .heading4 { CoachHeading(configuration: $0, top: 10, bottom: 4, size: 15, color: StrandPalette.textPrimary) }
        .heading5 { CoachHeading(configuration: $0, top: 10, bottom: 4, size: 13, color: StrandPalette.textSecondary) }
        .heading6 { CoachHeading(configuration: $0, top: 10, bottom: 4, size: 12, color: StrandPalette.textSecondary) }
        .paragraph { CoachParagraph(configuration: $0) }
        .listItem { CoachListItem(configuration: $0) }
        .blockquote { CoachBlockquote(configuration: $0) }
        .codeBlock { CoachCodeBlock(configuration: $0) }
        .thematicBreak { CoachThematicBreak() }
        .table { CoachTable(configuration: $0) }
        .tableCell { CoachTableCell(configuration: $0) }
}

// The block styles are concrete `View` types rather than inline closures: MarkdownUI is not annotated for
// Swift concurrency, and passing its opaque `some View` results out of a closure warns under Swift 6.

private struct CoachHeading: View {
    let configuration: BlockConfiguration
    let top: CGFloat
    let bottom: CGFloat
    let size: CGFloat
    let color: Color

    var body: some View {
        configuration.label
            .markdownMargin(top: top, bottom: bottom)
            .markdownTextStyle {
                FontWeight(.semibold)
                FontSize(size)
                ForegroundColor(color)
            }
    }
}

private struct CoachParagraph: View {
    let configuration: BlockConfiguration

    var body: some View {
        configuration.label
            .relativeLineSpacing(.em(0.22))
            .markdownMargin(top: 0, bottom: 8)
    }
}

private struct CoachListItem: View {
    let configuration: BlockConfiguration

    var body: some View {
        configuration.label
            .markdownMargin(top: .em(0.2))
    }
}

private struct CoachBlockquote: View {
    let configuration: BlockConfiguration

    var body: some View {
        configuration.label
            .padding(.leading, 12)
            .markdownTextStyle {
                ForegroundColor(StrandPalette.textSecondary)
            }
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(StrandPalette.accent.opacity(0.6))
                    .frame(width: 3)
            }
            .markdownMargin(top: 4, bottom: 8)
    }
}

private struct CoachCodeBlock: View {
    let configuration: CodeBlockConfiguration

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            configuration.label
                .relativeLineSpacing(.em(0.2))
                .markdownTextStyle {
                    FontFamilyVariant(.monospaced)
                    FontSize(.em(0.88))
                }
                .padding(10)
        }
        .background(StrandPalette.surfaceInset)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
            .strokeBorder(StrandPalette.hairline, lineWidth: 1))
        .markdownMargin(top: 4, bottom: 8)
    }
}

private struct CoachThematicBreak: View {
    var body: some View {
        StrandPalette.hairline
            .frame(height: 1)
            .markdownMargin(top: 10, bottom: 10)
    }
}

private struct CoachTable: View {
    let configuration: BlockConfiguration

    var body: some View {
        configuration.label
            .fixedSize(horizontal: false, vertical: true)
            .markdownTableBorderStyle(.init(color: StrandPalette.hairline))
            .markdownTableBackgroundStyle(
                .alternatingRows(Color.clear, StrandPalette.surfaceInset)
            )
            .markdownMargin(top: 4, bottom: 8)
    }
}

private struct CoachTableCell: View {
    let configuration: TableCellConfiguration

    var body: some View {
        configuration.label
            .markdownTextStyle {
                if configuration.row == 0 {
                    FontWeight(.semibold)
                }
                FontSize(.em(0.9))
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
            .relativeLineSpacing(.em(0.2))
    }
}
