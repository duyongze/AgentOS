#include <iostream>

#include "ashell_interface.h"

int main(int argc, char *argv[])
{
    (void)argc;
    (void)argv;
    ashell_interface_init();
    ashell_interface_deinit();

	return 0;
}