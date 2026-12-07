pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import qs.Common
import "DockBadges.js" as DockBadges

Singleton {
    id: root

    readonly property string configDir: Paths.configHome
    readonly property string filePath: configDir + "/tray.json"

    property bool storeReady: false
    property bool showItemId: false
    property bool invertPinnedItems: true
    property bool filterPassive: true
    property var pinnedItemIds: ["Fcitx"]

    readonly property var visibleItems: (SystemTray.items.values || []).filter(item => !root.filterPassive
                                                                                       || item.status
                                                                                       !== Status.Passive)
    readonly property var itemsInUserList: visibleItems.filter(item => root.pinnedItemIds.indexOf(item.id)
                                                                       !== -1)
    readonly property var itemsNotInUserList: visibleItems.filter(item => root.pinnedItemIds.indexOf(item.id)
                                                                          === -1)
    readonly property var pinnedItems: root.invertPinnedItems ? root.itemsNotInUserList : root.itemsInUserList
    readonly property var unpinnedItems: root.invertPinnedItems ? root.itemsInUserList :
                                                                  root.itemsNotInUserList

    function defaultConfig() {
        return {
            "showItemId": false,
            "invertPinnedItems": true,
            "pinnedItems": ["Fcitx"],
            "filterPassive": true
        };
    }

    function normalizeStringList(value) {
        if (!Array.isArray(value))
            return root.defaultConfig().pinnedItems;
        return value.filter(item => typeof item === "string" && item.length > 0);
    }

    function loadFromObject(parsed) {
        const defaults = root.defaultConfig();
        root.showItemId = typeof parsed.showItemId === "boolean" ? parsed.showItemId : defaults.showItemId;
        root.invertPinnedItems = typeof parsed.invertPinnedItems === "boolean" ? parsed.invertPinnedItems :
                                                                                 defaults.invertPinnedItems;
        root.filterPassive = typeof parsed.filterPassive === "boolean" ? parsed.filterPassive :
                                                                         defaults.filterPassive;
        root.pinnedItemIds = root.normalizeStringList(parsed.pinnedItems);
    }

    function save() {
        if (!root.storeReady)
            return;

        configFile.setText(JSON.stringify({
                                              "showItemId": root.showItemId,
                                              "invertPinnedItems": root.invertPinnedItems,
                                              "pinnedItems": root.pinnedItemIds,
                                              "filterPassive": root.filterPassive
                                          }, null, 2));
    }

    function iconForItem(item) {
        if (!item)
            return "";
        // OpenList can advertise a temporary tray PNG that no longer exists.
        // Its installed desktop icon remains available across app restarts.
        if (item.id === "tray-icon tray app main-tray" && item.title === "openlist-desktop")
            return ApplicationService.iconSource("openlist-desktop");
        // Baidu Netdisk only exports a 20px tray bitmap, which blurs on HiDPI
        // displays. Match its tooltip too: Chromium's tray ID is shared by apps.
        if (String(item.id || "").startsWith("chrome_status_icon_") && (item.tooltipTitle === "百度网盘" || item.tooltipTitle
                                                                        === "Baidu Netdisk"))
            return ApplicationService.iconSource("baidunetdisk");
        return item.icon || "";
    }

    function hasUnreadNotification(item) {
        if (!item)
            return false;
        // Use the same application identities and acknowledgement state as the
        // Dock. Conflicting tray metadata must not flash an unrelated app.
        const keys = [];
        for (const label of [item.id, item.title, item.tooltipTitle]) {
            if (!label)
                continue;
            const key = DockBadges.keyForNotification({
                                                          appName: label
                                                      }, ApplicationService.launcherApplications,
                                                      DockBadgeService.windows);
            if (key && keys.indexOf(key) === -1)
                keys.push(key);
        }
        return keys.length === 1 && DockBadgeService.countFor(keys[0]) > 0;
    }

    // Electron trays (QQ and others) export only a generic chrome_status_icon_*
    // ID with an empty title and tooltip; the owner process must name them.
    function needsOwnerName(item) {
        return !!item && String(item.id || "").startsWith("chrome_status_icon_") && !item.title &&
                !item.tooltipTitle;
    }

    function applicationNameForProcess(processName) {
        const name = String(processName || "").trim().toLowerCase();
        if (!name)
            return "";
        for (const application of ApplicationService.applications) {
            const id = String(application.id || "").replace(/\.desktop$/i, "").toLowerCase();
            const startupClass = String(application.startupClass || "").toLowerCase();
            if (id === name || startupClass === name)
                return String(application.name || processName);
        }
        return String(processName);
    }

    function getTooltipForItem(item, ownerName) {
        if (!item)
            return qsTr("Tray");

        const fallback = ownerName && root.needsOwnerName(item) ? ownerName : item.id;
        let result = item.tooltipTitle && item.tooltipTitle.length > 0 ? item.tooltipTitle : (item.title
                                                                                              && item.title.length
                                                                                              > 0 ? item.title :
                                                                                                    fallback);

        if (item.tooltipDescription && item.tooltipDescription.length > 0)
            result += " • " + item.tooltipDescription;
        if (root.showItemId)
            result += "\n[" + item.id + "]";
        return result;
    }

    function isPinned(itemId) {
        const listed = root.pinnedItemIds.indexOf(itemId) !== -1;
        return root.invertPinnedItems ? !listed : listed;
    }

    function setPinned(itemId, pinned) {
        if (!itemId || itemId.length === 0)
            return;

        const nextIds = root.pinnedItemIds.slice();
        const index = nextIds.indexOf(itemId);
        const shouldBeListed = root.invertPinnedItems ? !pinned : pinned;
        if ((index !== -1) === shouldBeListed)
            return;

        if (shouldBeListed)
            nextIds.push(itemId);
        else
            nextIds.splice(index, 1);

        root.pinnedItemIds = nextIds;
        root.save();
    }

    function setHidden(itemId, hidden) {
        root.setPinned(itemId, !hidden);
    }

    function togglePin(itemId) {
        root.setPinned(itemId, !root.isPinned(itemId));
    }

    Process {
        id: ensureStoreDir
        command: ["mkdir", "-p", root.configDir]
        running: true
        onExited: {
            root.storeReady = true;
            configFile.reload();
        }
    }

    FileView {
        id: configFile
        path: root.filePath

        onLoaded: {
            try {
                root.loadFromObject(JSON.parse(configFile.text().trim() || "{}"));
            } catch (error) {
                console.warn("TrayService failed to load:", error);
                root.loadFromObject(root.defaultConfig());
                root.save();
            }
        }

        onLoadFailed: {
            root.loadFromObject(root.defaultConfig());
            root.save();
        }
    }
}
