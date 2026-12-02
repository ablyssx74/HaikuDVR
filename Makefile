# Compiler definitions
CXX = g++
CXXFLAGS = -I./compat -Wall -O3 -fdata-sections -ffunction-sections -I./include -I/boot/system/develop/headers/private/shared
CXXFLAGS += -DAPP_LOCAL_VERSION=\"$(VERSION)\"


# Target binary definitions
GUI_TARGET = HaikuDVR
SERVER_TARGET = dvr_server
UPDATE_TARGET = HaikuDVRUpdateHelper
# The one place a release changes is the VERSION file: the program (and its update check), the package and the
# resource all take it from there.
VERSION := $(shell sed -n 's/.*\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' VERSION | head -1)
V_MAJOR := $(word 1,$(subst ., ,$(VERSION)))
V_MIDDLE := $(word 2,$(subst ., ,$(VERSION)))
V_MINOR := $(word 3,$(subst ., ,$(VERSION)))
PACKAGE_DIR := build/package
REVISION = 1

# Shared target architectures
UNAME_M := $(shell uname -m)
ifeq ($(UNAME_M), BePC)
    CXX = g++-x86 
    ARCH = x86_gcc2
    INCLUDE = -L/boot/system/lib/x86 
    is32bit = _x86
    LIBDIR = $(PACKAGE_DIR)/lib/x86
else
    CXX = g++
    ARCH = x86_64
    INCLUDE = -L/boot/system/lib
    LIBDIR = $(PACKAGE_DIR)/lib
endif

# Source mapping parameters
GUI_SRCS = HaikuDVR.cpp
GUI_OBJS = $(GUI_SRCS:.cpp=.o)
GUI_RSRCS = HaikuDVR.rsrc

SERVER_SRCS = dvr_server.cpp
SERVER_OBJS = $(SERVER_SRCS:.cpp=.o)
SERVER_RSRCS = dvr_server.rsrc 

# Shared linking assets
LIBS = -L./libhdhomerun -lhdhomerun -lbe -ltranslation -lcurl -lnetwork -ltracker -lshared -lsqlite3
RPATH = -Wl,-rpath=$$ORIGIN/lib

# OPTIMIZED: Added garbage collection linking flags and symbol stripping (-s)
LDFLAGS = $(INCLUDE) -Wl,--gc-sections -s

# Master target execution rule
all: libhdhomerun_build $(GUI_TARGET) $(SERVER_TARGET)

# Rule to jump into the subdirectory and compile the library
libhdhomerun_build:
	$(MAKE) -C libhdhomerun

# Link the graphical desktop client binary
$(GUI_TARGET): $(GUI_OBJS) $(GUI_RSRCS)
	$(CXX) $(CXXFLAGS) $(LDFLAGS) -o $(GUI_TARGET) $(GUI_OBJS) $(LIBS) $(RPATH)
	xres -o $(GUI_TARGET) $(GUI_RSRCS)
	mimeset -f $(GUI_TARGET)

# Link the headless background server binary
$(SERVER_TARGET): $(SERVER_OBJS) $(SERVER_RSRCS)
	$(CXX) $(CXXFLAGS) $(LDFLAGS) -o $(SERVER_TARGET) $(SERVER_OBJS) $(LIBS) $(RPATH)
	xres -o $(SERVER_TARGET) $(SERVER_RSRCS) 
	mimeset -f $(SERVER_TARGET)

# The program's resource has its version fields filled in from VERSION
HaikuDVR.rsrc: HaikuDVR.rdef VERSION
	sed -e 's/@V_MAJOR@/$(V_MAJOR)/' -e 's/@V_MIDDLE@/$(V_MIDDLE)/' -e 's/@V_MINOR@/$(V_MINOR)/' -e 's/@VERSION@/$(VERSION)/' $< > HaikuDVR.version.rdef
	rc -o $@ HaikuDVR.version.rdef

# The version is compiled in: a new VERSION means a new build of the file that shows it
HaikuDVR.o: VERSION

# Compile visual layout script components
%.rsrc: %.rdef
	rc -o $@ $<

# General object file compilation hooks
%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

# The download window for a newer version (started by HaikuDVR a few seconds after it opens)
$(UPDATE_TARGET): update_helper.cpp update_helper.rdef
	$(CXX) -std=c++17 -O2 -Wall -I./compat -I/boot/system/develop/headers/private/interface \
		-I/boot/system/develop/headers/private/shared -o $(UPDATE_TARGET) update_helper.cpp $(LDFLAGS) -lbe -lshared -lcurl
	rc -o update_helper.rsrc update_helper.rdef
	xres -o $(UPDATE_TARGET) update_helper.rsrc
	mimeset -f $(UPDATE_TARGET)

# Deep system cleaning target
clean:
	rm -f *.o *.rsrc *.version.rdef $(GUI_TARGET) $(SERVER_TARGET) $(UPDATE_TARGET)
	rm -f $(NAME) *.hpkg
	rm -rf build
	$(MAKE) -C libhdhomerun clean

.PHONY: all clean libhdhomerun_build



release: all $(UPDATE_TARGET)
	@[ -n "$(PACKAGE_DIR)" ] || { echo "PACKAGE_DIR is undefined"; exit 1; }
	rm -rf "./$(PACKAGE_DIR)"
	mkdir -p $(PACKAGE_DIR)
	sed -e 's/$$(GUI_TARGET)/$(GUI_TARGET)/g' -e 's/$$(REVISION)/$(REVISION)/g' -e 's/$$(is32bit)/$(is32bit)/g' -e 's/$$(VERSION)/$(VERSION)/g' -e 's/$$(ARCH)/$(ARCH)/' -e 's/$$(YEAR)/$(shell date +%Y)/' $(GUI_TARGET).tpl > $(PACKAGE_DIR)/.PackageInfo
	mkdir -p $(PACKAGE_DIR)/apps
	mkdir -p $(PACKAGE_DIR)/bin
	mkdir -p $(PACKAGE_DIR)/servers
	mkdir -p $(LIBDIR)
	mkdir -p $(PACKAGE_DIR)/data/launch
	mkdir -p $(PACKAGE_DIR)/data/deskbar/menu/Applications
	cp $(GUI_TARGET) $(PACKAGE_DIR)/apps/$(GUI_TARGET)
	cp $(SERVER_TARGET) $(PACKAGE_DIR)/servers/$(SERVER_TARGET)
	cp libhdhomerun/libhdhomerun.so $(LIBDIR)/libhdhomerun.so
	mkdir -p $(PACKAGE_DIR)/data/HaikuDVR
	cp $(UPDATE_TARGET) $(PACKAGE_DIR)/data/HaikuDVR/$(UPDATE_TARGET)
	cp dvr_server.launch $(PACKAGE_DIR)/data/launch/dvr_server
	ln -s ../apps/$(GUI_TARGET) $(PACKAGE_DIR)/bin/$(GUI_TARGET)
	ln -s ../../../../apps/$(GUI_TARGET) $(PACKAGE_DIR)/data/deskbar/menu/Applications/$(GUI_TARGET)
	package create -C $(PACKAGE_DIR) $(GUI_TARGET)-$(VERSION)-$(REVISION)-$(ARCH).hpkg	



