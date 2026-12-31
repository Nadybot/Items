// Command page renders a Markdown file as the HTML page of the site.
//
//	page README.md > index.html
package main

import (
	"bytes"
	_ "embed"
	"fmt"
	"html/template"
	"io"
	"os"
	"strings"

	"github.com/yuin/goldmark"
	"github.com/yuin/goldmark/extension"
	"github.com/yuin/goldmark/parser"
)

//go:embed page.html
var layout string

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintln(os.Stderr, "usage: page <markdown file>")
		os.Exit(2)
	}
	markdown, err := os.ReadFile(os.Args[1])
	if err == nil {
		err = Render(os.Stdout, markdown)
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "page:", err)
		os.Exit(1)
	}
}

// Render writes the page. Its title is the first line, which must be a
// heading.
func Render(w io.Writer, markdown []byte) error {
	first, _, _ := strings.Cut(string(markdown), "\n")
	title, ok := strings.CutPrefix(first, "# ")
	if !ok {
		return fmt.Errorf("the first line is not a heading: %q", first)
	}
	md := goldmark.New(
		goldmark.WithExtensions(extension.GFM),
		goldmark.WithParserOptions(parser.WithAutoHeadingID()),
	)
	var body bytes.Buffer
	if err := md.Convert(markdown, &body); err != nil {
		return err
	}
	page, err := template.New("page").Parse(layout)
	if err != nil {
		return err
	}
	return page.Execute(w, map[string]any{
		"Title": strings.TrimSpace(title),
		"Body":  template.HTML(body.String()),
	})
}
