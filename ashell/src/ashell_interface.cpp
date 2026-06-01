#include "ashell_interface.h"

#include <iostream>

std::ostream* ashell_os = &std::cout;

int set_ashell_out() {
	ashell_os = &std::cout;
	return 0;
}

std::ostream& ashell_out() {
	return *ashell_os;
}

int ashell_interface_init(void) {
	ashell_out() << __FUNCTION__ << std::endl;
	return 0;
}

int ashell_interface_deinit(void) {
	ashell_out() << __FUNCTION__ << std::endl;
	return 0;
}