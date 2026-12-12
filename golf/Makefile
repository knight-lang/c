override CFLAGS+=-Wextra -Wextra -Wpedantic
# override CFLAGS+=-Wall -Wpedantic -Wextra -Werror -Wno-parentheses -Wno-empty-body
ifdef DEBUG
override CFLAGS+=-g -fsanitize=address,undefined
else
CFLAGS=-O1
endif

.PHONY: clean

run: | golf3-expanded
	./golf3-expanded

golf3-expanded: golf3-expanded.o
	$(CC) $(CFLAGS) $^ -o $<

golf: golf.o
	$(CC) $(CFLAGS) golf.o -o golf

expanded: expanded.o
	$(CC) $(CFLAGS) expanded.o -o expanded

%.o: %.c
	$(CC) $(CFLAGS) -c $<

clean:
	-@rm *.o expanded golf
