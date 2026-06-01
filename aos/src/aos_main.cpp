#include <iostream>

#include "aos_interface.h"

int main(int argc, char *argv[])
{
    (void)argc;
    (void)argv;
	aos_interface_init();
	aos_interface_deinit();
	return 0;
}