#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

int main(int argc, char* argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(
        "interval", qEnvironmentVariable("QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL", "(unset)"));
    engine.loadFromModule("Repro", "Main");
    return app.exec();
}
