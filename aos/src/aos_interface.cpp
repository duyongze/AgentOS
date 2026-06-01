#include "aos_interface.h"

#include <iostream>

std::ostream *aos_os = &std::cout;

int set_aos_out() {
	aos_os = &std::cout;
	return 0;
}

std::ostream &aos_out() {
	return *aos_os;
}

int aos_interface_init(void) {
	aos_out() << __FUNCTION__ << std::endl;
	return 0;
}

int aos_interface_deinit(void) {
	aos_out() << __FUNCTION__ << std::endl;
	return 0;
}