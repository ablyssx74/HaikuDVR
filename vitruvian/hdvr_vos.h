// HaikuDVR on Vitruvian. Include after the Be headers. On Haiku this only defines HVR() as the path it is given.
//
// Vitruvian keeps the system in /system and users in /home, and /boot is Linux's boot folder, so the program's Haiku
// paths are translated. It also has no launch daemon for programs: HaikuDVR starts dvr_server itself and links it into
// the boot launch folder, so that recordings are made without HaikuDVR being opened first.
#pragma once

#ifndef HDVR_VITRUVIAN
#define HVR(path) (path)
#define HDVR_ListView BListView
#else

#include <Application.h>
#include <Directory.h>
#include <Entry.h>
#include <ListView.h>
#include <FindDirectory.h>
#include <Message.h>
#include <Messenger.h>
#include <Path.h>
#include <Roster.h>
#include <Window.h>
#include <SymLink.h>
#include <OS.h>
#include <fcntl.h>
#include <mutex>
#include <set>
#include <string>
#include <thread>
#include <string.h>
#include <unistd.h>

#define HVR(path) hdvr_vos::Path(path)

namespace hdvr_vos {

// the Vitruvian path for a Haiku one; the result stays valid for the life of the program
inline const char* Path(const char* haiku)
{
	static std::mutex lock;
	static std::set<std::string> paths;

	std::string path = haiku;
	auto starts = [&](const char* prefix) { return path.compare(0, strlen(prefix), prefix) == 0; };
	auto change = [&](const char* prefix, const std::string& to) { path.replace(0, strlen(prefix), to); };
	BPath found;
	if (starts("/boot/home/config/settings") && find_directory(B_USER_SETTINGS_DIRECTORY, &found) == B_OK)
		change("/boot/home/config/settings", found.Path());
	else if (starts("/boot/home") && find_directory(B_USER_DIRECTORY, &found) == B_OK)
		change("/boot/home", found.Path());
	else if (starts("/boot/system/bin/"))
		change("/boot/system/bin/", "/usr/bin/");
	else if (starts("/boot/system/"))
		change("/boot/system/", "/system/");

	std::lock_guard<std::mutex> guard(lock);
	return paths.insert(path).first->c_str();
}

static const char* const kRecorderSignature = "application/x-vnd.haikuhdhomerun-dvr";

// Starts dvr_server if it is not running; with "restart", ends a running one first (it reads its settings at start).
inline void RunRecorder(bool restart)
{
	// the installed one, else the one beside this program (a build that is not installed)
	BPath server(Path("/boot/system/servers/dvr_server"));
	const bool installed = BEntry(server.Path()).Exists();
	if (!installed) {
		app_info info;
		BPath own;
		if (be_app->GetAppInfo(&info) != B_OK || own.SetTo(&info.ref) != B_OK || own.GetParent(&server) != B_OK
			|| server.Append("dvr_server") != B_OK)
			return;
	}

	// (before looking whether one is running: it may be one that was not started from the boot launch folder)
	if (installed) {
		BPath launch;
		if (find_directory(B_USER_SETTINGS_DIRECTORY, &launch) == B_OK && launch.Append("boot/launch") == B_OK
			&& create_directory(launch.Path(), 0755) == B_OK) {
			BDirectory folder(launch.Path());
			if (!folder.Contains("dvr_server"))
				folder.CreateSymLink("dvr_server", server.Path(), NULL);
		}
	}

	if (be_roster->IsRunning(kRecorderSignature)) {
		if (!restart)
			return;
		BMessenger(kRecorderSignature).SendMessage(B_QUIT_REQUESTED);
		for (int i = 0; i < 300 && be_roster->IsRunning(kRecorderSignature); i++)
			snooze(100000);
		if (be_roster->IsRunning(kRecorderSignature))
			return;
	}

	if (fork() == 0) {
		setsid();
		const int nothing = open("/dev/null", O_RDWR);
		for (int fd = 0; fd < 3; fd++)
			dup2(nothing, fd);
		for (int fd = 3; fd < 1024; fd++)
			close(fd);
		execl(server.Path(), server.Path(), (char*)NULL);
		_exit(127);
	}
}

// (on a thread of its own: ending a running one can take several seconds)
inline void StartRecorder(bool restart)
{
	std::thread(RunRecorder, restart).detach();
}

// Vitruvian's BListView times a double click against system_time(), which its events' "when" does not count in, so it
// never sees one. The events' click count is right.
class ListView : public BListView {
public:
	ListView(const char* name, list_view_type type) : BListView(name, type) {}
	ListView(BRect frame, const char* name, list_view_type type) : BListView(frame, name, type) {}

	void MouseDown(BPoint where) override
	{
		BMessage* message = Window()->CurrentMessage();
		const int32 index = IndexOf(where);
		if (message->GetInt32("clicks", 1) == 2 && (message->GetInt32("buttons", 0) & B_PRIMARY_MOUSE_BUTTON) != 0
			&& index >= 0 && index == CurrentSelection()) {
			Invoke();
			return;
		}
		BListView::MouseDown(where);
	}
};

}   // namespace hdvr_vos
#define HDVR_ListView hdvr_vos::ListView
#endif
