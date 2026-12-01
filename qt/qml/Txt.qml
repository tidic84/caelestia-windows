import QtQuick

// Texte en Rubik 13 px (corps de l'interface)
Text {
    // chiffres a chasse fixe (font-variant-numeric: tabular-nums)
    property bool tnum: false
    property int weight: Font.Normal
    font.family: Theme.font
    // taille en pixels CSS (fractionnaire : 11.5, 12.5...) ; 1 pt = 4/3 px
    property real px: 13
    font.pointSize: px * 0.75
    font.weight: weight
    font.features: tnum ? { "tnum": 1 } : {}
    color: Theme.ink
    verticalAlignment: Text.AlignVCenter
    // texte brut par defaut : en AutoText, un titre venu d'ailleurs (objet de
    // mail, notification, morceau, agenda) contenant <img src=...> ferait
    // charger l'image (pixel espion, file://serveur -> empreinte NTLM).
    // Les textes avec balisage le demandent : textFormat: Text.StyledText
    textFormat: Text.PlainText
}
