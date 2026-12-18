# 匯出所有可列印零件 STL 與預覽圖
#   make          -> stl/*.stl + png/*.png
#   make stl      -> 只匯出 STL
# 無螢幕環境（CI / container）產生 PNG 需要 xvfb-run。

OPENSCAD ?= openscad
XVFB     := $(shell command -v xvfb-run >/dev/null 2>&1 && echo "xvfb-run -a")
PARTS    := body body_with_stand divider back_cover base gasket switch_slider fit_test_glass fit_test_corner fit_test_side
DEPS     := params.scad vindstyrka_case.scad board_esp32s3_lcd28b.scad

STLS := $(PARTS:%=stl/%.stl) models/esp32s3_lcd28b.stl
PNGS := $(PARTS:%=png/%.png) png/assembly.png png/assembly_exploded.png png/assembly_exploded_front.png png/assembly_back.png png/assembly_integrated.png png/assembly_integrated_back.png png/section.png png/side_right.png png/fit_test_assembly.png png/fit_test_assembly_right.png png/fit_test_assembly_bottom.png png/fit_test_assembly_back.png png/fit_test_assembly_front.png png/board.png

all: stl png
stl: $(STLS)
png: $(PNGS)

stl/%.stl: parts/%.scad $(DEPS)
	@mkdir -p stl
	$(OPENSCAD) -o $@ $<

# 開發板模型（參考用，非列印件）
models/esp32s3_lcd28b.stl: board_esp32s3_lcd28b.scad params.scad
	$(OPENSCAD) -o $@ $<

png/%.png: parts/%.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --render --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow -o $@ $<

png/assembly.png: assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,70,0,-35,0 -o $@ $<

png/assembly_back.png: assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,70,0,145,0 -o $@ $<

png/assembly_integrated.png: assembly_integrated.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,70,0,-35,0 -o $@ $<

png/assembly_integrated_back.png: assembly_integrated.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,70,0,145,0 -o $@ $<

png/assembly_exploded.png: assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,62,0,135,0 -D explode=1 -o $@ $<

png/assembly_exploded_front.png: assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,62,0,320,0 -D explode=1 -o $@ $<

png/section.png: section.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --colorscheme=Tomorrow \
		--camera=28,22,38,70,0,55,240 -o $@ $<

png/side_right.png: side_right.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=900,1200 --projection=o --viewall --autocenter --colorscheme=Tomorrow \
		--camera=0,0,0,90,0,90,0 -o $@ $<

png/fit_test_assembly.png: fit_test_assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --viewall --autocenter --colorscheme=Tomorrow \
		--camera=0,0,0,55,0,150,0 -o $@ $<

png/fit_test_assembly_right.png: fit_test_assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1000,1200 --viewall --autocenter --colorscheme=Tomorrow \
		--camera=0,0,0,80,0,115,0 -D explode_side=6 -o $@ $<

png/fit_test_assembly_bottom.png: fit_test_assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,900 --viewall --autocenter --colorscheme=Tomorrow \
		--camera=0,0,0,150,0,160,0 -o $@ $<

png/fit_test_assembly_back.png: fit_test_assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1000,1300 --projection=o --viewall --autocenter --colorscheme=Tomorrow \
		--camera=0,0,0,90,0,180,0 -o $@ $<

png/fit_test_assembly_front.png: fit_test_assembly.scad $(DEPS)
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1000,1300 --projection=o --viewall --autocenter --colorscheme=Tomorrow \
		--camera=0,0,0,90,0,0,0 -o $@ $<

png/board.png: board_esp32s3_lcd28b.scad params.scad
	@mkdir -p png
	$(XVFB) $(OPENSCAD) --imgsize=1200,1200 --autocenter --viewall --colorscheme=Tomorrow \
		--camera=0,0,0,65,0,150,0 -o $@ $<

clean:
	rm -rf stl png

.PHONY: all stl png clean
