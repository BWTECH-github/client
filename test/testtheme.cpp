/*
 *    This software is in the public domain, furnished "as is", without technical
 *    support, and with no warranty, express or implied, as to its usefulness for
 *    any purpose.
 *
 */

#include <QtTest>

#include "libsync/theme.h"
#include "resources/iconresources.h"

using namespace OCC;

class TestTheme : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    // Regression: nach dem Merge von upstream 7.2 lieferte applicationIconName()
    // "owncloud.online-icon" (APPLICATION_SHORTNAME), die Ressource heißt aber
    // owncloud-online-icon.svg (APPLICATION_ICON_NAME). Alle Fenster, der Tray-Eintrag
    // und die Update-Dialoge zeigten dadurch ein Platzhaltersymbol.
    void testBrandingIconsExist_data()
    {
        QTest::addColumn<QString>("name");
        const auto *theme = Theme::instance();
        QTest::newRow("applicationIconName") << theme->applicationIconName();
        QTest::newRow("aboutIconName") << theme->aboutIconName();
        QTest::newRow("wizardHeaderLogoName") << theme->wizardHeaderLogoName();
    }

    void testBrandingIconsExist()
    {
        QFETCH(QString, name);
        QVERIFY2(!IconResources::findIconPath(QStringLiteral("universal"), name).isEmpty(), qPrintable(name));
    }

    // Hilfe und Konflikthilfe führen ins Handbuch des Desktop-Clients; die frühere Seite owncloud.online/conflicts.html
    // gab es nie (404), die Startseite von owncloud.online ist keine Hilfe
    void testHelpLinksPointToClientManual()
    {
        const QUrl help(Theme::instance()->helpUrl());
        QCOMPARE(help.scheme(), QStringLiteral("https"));
        QCOMPARE(help.host(), QStringLiteral("docs.owncloud.online"));
        QCOMPARE(help.path(), QStringLiteral("/user/desktop-client"));

        const QUrl conflicts(Theme::instance()->conflictHelpUrl());
        QCOMPARE(conflicts.adjusted(QUrl::RemoveFragment), help);
        QCOMPARE(conflicts.fragment(), QStringLiteral("wenn-dieselbe-datei-zweimal-geaendert-wurde"));
    }

    // ein Theme ohne Hilfe zeigt auch keinen Konfliktlink
    void testNoConflictLinkWithoutHelp()
    {
        class NoHelpTheme : public Theme
        {
        public:
            QString helpUrl() const override { return {}; }
        };
        const NoHelpTheme theme;
        QVERIFY(theme.conflictHelpUrl().isEmpty());
    }

    // Marken-Clients zeigten statt ihres Logos einen Papierkorb (Platzhalter): Die Theme-Klasse der Marke nennt das
    // Programmsymbol ohne "-icon", und die Vorgaben der Basisklasse kannten die Logos der Marke nicht
    void testBrandThemeFindsItsLogos()
    {
        class BrandTheme : public Theme
        {
        public:
            QString applicationIconName() const override { return QStringLiteral("owncloud-online"); }
        };
        class PlainTheme : public Theme
        {
        };
        const QString universal = QStringLiteral("universal");
        const BrandTheme theme;
        QVERIFY(IconResources::findIconPath(universal, theme.applicationIconName()).endsWith(QStringLiteral("/owncloud-online-icon.svg")));
        QVERIFY(IconResources::findIconPath(universal, theme.aboutIconName()).endsWith(QStringLiteral("/owncloud-online-icon.svg")));
        QVERIFY(IconResources::findIconPath(universal, PlainTheme().applicationIconName()).endsWith(QStringLiteral("/owncloud-online-icon.svg")));
        QCOMPARE(theme.wizardHeaderLogoName(), QStringLiteral("wizard_logo"));
        QCOMPARE(theme.wizardFooterLogoName(), QStringLiteral("wizard_footer_logo"));
        QVERIFY(Theme::instance()->wizardFooterLogoName().isEmpty());
        QVERIFY(IconResources::findIconPath(universal, QStringLiteral("gibt-es-nicht")).isEmpty());
    }

    // der Info-Text nennt die Marke, nicht owncloud.online
    void testAboutNamesTheBrand()
    {
        class BrandTheme : public Theme
        {
        public:
            QString appNameGUI() const override { return QStringLiteral("Beispiel & Co"); }
        };
        QVERIFY(BrandTheme().about().contains(QStringLiteral("Beispiel &amp; Co Desktop Client")));
        QVERIFY(!BrandTheme().about().contains(QStringLiteral("owncloud.online Desktop Client")));
        QVERIFY(Theme::instance()->about().contains(QStringLiteral("owncloud.online Desktop Client")));
        QVERIFY(!Theme::instance()->about().contains(QLatin1Char('%')));
    }
};

QTEST_GUILESS_MAIN(TestTheme)
#include "testtheme.moc"
