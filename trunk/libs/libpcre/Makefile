SRC_NAME=pcre-8.43
SRC_URL=https://ftp.exim.org/pub/pcre/pcre-8.43.zip

SRC_SHA256=ae236dc25d7e0e738a94e103218e0085eb02ff9bd98f637b6e061a48decdb433

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

download_test:
	( if [ ! -f $(SRC_NAME).zip ]; then \
		wget -t5 --timeout=20 --no-check-certificate -O $(SRC_NAME).zip $(SRC_URL); \
	fi ; \
	if [ -n "$(SRC_SHA256)" ]; then \
		echo "$(SRC_SHA256)  $(SRC_NAME).zip" | sha256sum -c - ; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		unzip -qq $(SRC_NAME).zip ; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		make configure && touch config_done; \
	fi )

configure:
	( cd $(SRC_NAME) ; \
	./configure \
		--prefix=$(STAGEDIR) \
		--enable-utf8 \
		--enable-unicode-properties \
		--enable-pcre16 \
		--disable-cpp \
		--with-match-limit-recursion=16000 \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \
	rm -rf $(SRC_NAME)
	rm -f config_done

install:
	$(MAKE) -C $(SRC_NAME) install DESTDIR=""

romfs:
	#cp -fP $(DESTDIR)/lib/libpcre.so* $(ROMFSDIR)/lib
