import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation

    Slide {
        Rectangle { anchors.fill: parent; color: "#1B1D2A" }
        Text {
            anchors.centerIn: parent
            text: "Benvenuto in Kenoma OS"
            color: "#F7761C"
            font.pixelSize: 30
        }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#1B1D2A" }
        Text {
            anchors.centerIn: parent
            text: "La tua Fucina ti aspetta:\nPodcast, Musica, Scuola, Progetti e App."
            horizontalAlignment: Text.AlignHCenter
            color: "#F4F1EC"
            font.pixelSize: 22
        }
    }
}
