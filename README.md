# Royal Relationships

A web app that displays the family relationship between any two British monarchs.

🔗 **Live site:** <https://rels.lineofsuccession.co.uk/>

## What it does

Select any two British monarchs from the dropdown menus and the app will calculate and display their family relationship, along with a diagram of the connecting ancestors.

## Repository structure

```
.
├── rels                  # Perl script – reads monarchs.csv and writes docs/data.js
├── monarchs.csv          # Source data: all monarchs and key ancestors
├── lib/
│   └── Person.pm         # Perl class representing a person/monarch
└── docs/                 # GitHub Pages root (the live website)
    ├── index.html
    ├── rels.js           # Front-end JavaScript
    └── data.js           # Generated – do not edit by hand
```

## Dependencies

Install the required Perl modules with [cpanminus](https://metacpan.org/pod/App::cpanminus):

```bash
cpanm --installdeps .
```

## Regenerating the data

After any change to `monarchs.csv` or `lib/Person.pm`, regenerate `docs/data.js`:

```bash
perl rels monarchs.csv
```

The generator also updates the `data.js` URL in `docs/index.html` with a
content hash. Commit the changed source file(s), `docs/data.js`, and
`docs/index.html` together so GitHub Pages deploys matching files.

For returning visitors to receive updates promptly, configure the hosting and
Cloudflare cache rules so HTML revalidates promptly (for example,
`Cache-Control: no-cache`). Ensure any custom Cloudflare cache key includes the
`v` query parameter for `data.js`. Check the live response headers and cache
rules after deployment; these settings are not controlled by this repository.
With these settings, updates do not require a routine Cloudflare cache purge.

## Part of the Line of Succession family

This site is part of a broader set of tools at <https://lineofsuccession.co.uk/>.
