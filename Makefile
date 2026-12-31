NAME = fidelity_import
PREFIX = /usr/local

install:
	sed 's!%LIB%!${PREFIX}/lib/${NAME}!g' < fidelity_import > ${PREFIX}/bin/fidelity_import
	chown root:bin ${PREFIX}/bin/fidelity_import
	chmod 755 ${PREFIX}/bin/fidelity_import
	rm -rf ${PREFIX}/lib/${NAME}
	cp -r lib ${PREFIX}/lib/${NAME}

uninstall:
	rm -rf ${PREFIX}/bin/${NAME} ${PREFIX}/lib/${NAME}

.PHONY: install uninstall
