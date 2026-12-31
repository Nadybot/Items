package main

import (
	"bytes"
	"strings"
	"testing"
)

func TestRender(t *testing.T) {
	var out bytes.Buffer
	err := Render(&out, []byte("# Items & more\n\n## Files\n\n| A |\n|---|\n| [x](https://example.com/x.json) |\n"))
	if err != nil {
		t.Fatal(err)
	}
	for _, want := range []string{
		"<title>Items &amp; more</title>",
		`<h2 id="files">Files</h2>`,
		`<td><a href="https://example.com/x.json">x</a></td>`,
	} {
		if !strings.Contains(out.String(), want) {
			t.Errorf("%q is missing in\n%s", want, out.String())
		}
	}
}

func TestRenderWithoutHeading(t *testing.T) {
	if err := Render(&bytes.Buffer{}, []byte("text\n")); err == nil {
		t.Error("a document without a heading accepted")
	}
}
