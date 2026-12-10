package main

// photos píše zadání fotek (JSONL) pro run_photos.py na L40S: hotové jídlo, každý krok
// postupu, každá surovina a každý nástroj. Fotky nahradily komiks (Ol1n 16. 11. 2026),
// komiks zůstává jako volitelný styl.
//
//	go run ./cmd/papanek-enrich photos -out ../out/photo_jobs.jsonl
//	rsync ../out/photo_jobs.jsonl tcloud:/srv/work/papanek/ && ssh tcloud python3 run_photos.py …

import (
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"strings"

	"github.com/lioilsources/papanek/tools/internal/content"
	"github.com/lioilsources/papanek/tools/internal/ontology"
)

// Fotografický styl pro celou appku: přirozené světlo, domácí kuchyně, žádný text.
const photoStyle = "professional food photography, photorealistic, natural soft window light, " +
	"shallow depth of field, 50mm lens, true-to-life colours, realistic textures, high detail, " +
	"no text, no letters, no labels, no watermark"

const studioStyle = "studio product photograph, photorealistic, centered, the whole object visible with some margin, " +
	"isolated on a seamless plain warm white background, soft diffused light, gentle natural shadow, sharp focus, " +
	"no text, no letters, no labels, no packaging, no watermark"

type photoJob struct {
	Name   string `json:"name"`  // relativní cesta bez přípony: hero/<slug>, step/<slug>_02, ing/<slug>, tool/<slug>
	Model  string `json:"model"` // qwen | schnell
	Prompt string `json:"prompt"`
	Seed   int64  `json:"seed"`
}

type tool struct {
	Slug  string   `yaml:"slug"`
	CS    string   `yaml:"cs"`
	EN    string   `yaml:"en"`
	Match []string `yaml:"match"`
	Photo string   `yaml:"photo"`
}

func photosCmd(args []string) {
	fs := flag.NewFlagSet("photos", flag.ExitOnError)
	dir := fs.String("recipes", "../seed/recipes", "adresář receptů")
	ingFile := fs.String("ingredients", "../seed/ingredients.yaml", "ontologie surovin")
	toolFile := fs.String("tools", "../seed/tools.yaml", "katalog nástrojů")
	out := fs.String("out", "../out/photo_jobs.jsonl", "výstup JSONL")
	dishModel := fs.String("dish-model", "qwen", "model pro jídla a kroky (qwen|schnell)")
	itemModel := fs.String("item-model", "schnell", "model pro suroviny a nástroje")
	_ = fs.Parse(args)

	var jobs []photoJob
	files, _ := filepath.Glob(filepath.Join(*dir, "*", "*.yaml"))
	for _, f := range files {
		r, err := ontology.LoadYAML[content.Recipe](f)
		if err != nil {
			log.Fatalf("%s: %v", f, err)
		}
		jobs = append(jobs, photoJob{"hero/" + r.Slug, *dishModel, heroPhotoPrompt(r), seedFor(r.Slug)})
		for i, s := range r.EN.Steps {
			name := fmt.Sprintf("step/%s_%02d", r.Slug, i+1)
			jobs = append(jobs, photoJob{name, *dishModel, stepPhotoPrompt(r, i, stepScene(s)), seedFor(name)})
		}
	}
	ings, err := ontology.LoadYAML[[]ontology.Ingredient](*ingFile)
	if err != nil {
		log.Fatal(err)
	}
	for _, in := range ings {
		p := "a photo of " + in.EN + " as a cooking ingredient, a typical home-cooking amount as bought in a grocery store, fresh and appetising, " + studioStyle
		jobs = append(jobs, photoJob{"ing/" + in.Slug, *itemModel, p, seedFor("ing/" + in.Slug)})
	}
	tools, err := ontology.LoadYAML[[]tool](*toolFile)
	if err != nil {
		log.Fatal(err)
	}
	for _, t := range tools {
		p := "a photo of " + t.Photo + ", a kitchen utensil, clean and new, " + studioStyle
		jobs = append(jobs, photoJob{"tool/" + t.Slug, *itemModel, p, seedFor("tool/" + t.Slug)})
	}

	if err := os.MkdirAll(filepath.Dir(*out), 0o755); err != nil {
		log.Fatal(err)
	}
	f, err := os.Create(*out)
	if err != nil {
		log.Fatal(err)
	}
	defer f.Close()
	enc := json.NewEncoder(f)
	for _, j := range jobs {
		if err := enc.Encode(j); err != nil {
			log.Fatal(err)
		}
	}
	fmt.Printf(`{"photo_jobs":%d}`+"\n", len(jobs))
}

func heroPhotoPrompt(r content.Recipe) string {
	p := strings.TrimSuffix(strings.TrimSpace(r.ImagePrompt), ".")
	if p == "" {
		p = "a plate of " + r.EN.Title
	}
	surface := surfaces[seedFor(r.Slug)%int64(len(surfaces))]
	if r.Pack == "christmas" {
		// Cukroví na vánočním stole: talíř, ne porce.
		surface = festive[seedFor(r.Slug)%int64(len(festive))]
		return "Close-up photo of homemade Christmas cookies, " + r.EN.Title + ": " + p + hints(p+" "+r.EN.Title) +
			". The cookies fill most of the frame, shot from a 45 degree angle, arranged on a plate on " + surface +
			", warm cosy Christmas evening light, blurred background with soft fairy lights, " + photoStyle
	}
	return "Close-up photo of the finished dish " + r.EN.Title + ": " + p + hints(p+" "+r.EN.Title) +
		". The food fills most of the frame, shot from a 45 degree angle, freshly served and appetising, " +
		"home-style portion on " + surface + ", blurred background, " + photoStyle
}

// Vánoční stůl pod cukrovím.
var festive = []string{
	"a wooden table with fir branches and a red ribbon", "a white linen tablecloth with pine cones", "a dark wooden table with cinnamon sticks and star anise",
	"a red checked tablecloth with fir sprigs", "a rustic table with walnuts and a candle", "a light table with dried orange slices and fir branches",
}

// Povrchy pod talířem, aby jídla nevypadala jako z jednoho focení.
var surfaces = []string{
	"a rustic wooden table", "a light linen tablecloth", "a grey stone countertop", "a white marble surface",
	"a dark slate board", "a pale oak table with a folded napkin", "a blue ceramic-tiled table", "a warm terracotta surface",
}

// stepPhotoPrompt popisuje jeden krok jako fotku z domácí kuchyně: ruce kuchaře, suroviny a
// nádobí z kroku, jídlo v rozpracovaném stavu. Název jídla dostane jen poslední krok: jinak ho
// model kreslí hotové už do prvního kroku (bramboráky v míse při strouhání).
func stepPhotoPrompt(r content.Recipe, i int, text string) string {
	n := len(r.EN.Steps)
	if i == n-1 {
		return fmt.Sprintf("A photo of the last cooking step of %s at home: %s"+
			" Show exactly this moment: the cook's hands, the food and the kitchen tools used,"+
			" on a home kitchen counter or stove, close-up from the cook's point of view. %s",
			r.EN.Title, ensureDot(text)+hints(text+" "+r.EN.Title), photoStyle)
	}
	return fmt.Sprintf("A photo of a home cooking step: %s"+
		" Show only this moment and only the ingredients named in it, in the state they are in right now"+
		" (step %d of %d, the dish is not finished yet): the cook's hands doing this action and the kitchen tools used,"+
		" on a home kitchen counter or stove, close-up from the cook's point of view."+
		" Nothing cooked, fried, baked or plated yet unless this step says so, no finished dish anywhere in the frame. %s",
		ensureDot(text)+hints(text), i+1, n, photoStyle)
}

// stepScene is what the step photo shows: the hand-written photo description when the
// step has one, otherwise the step text.
func stepScene(s content.Step) string {
	if p := strings.TrimSpace(s.Photo); p != "" {
		return p
	}
	return s.Text
}

func hints(s string) string {
	low := strings.ToLower(s)
	var out string
	for k, h := range dishHints {
		if strings.Contains(low, k) {
			out += " (" + h + ")"
		}
	}
	return out
}

func ensureDot(s string) string {
	s = strings.TrimSpace(s)
	if strings.HasSuffix(s, ".") {
		return s
	}
	return s + "."
}
