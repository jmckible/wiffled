# Wiffled

The home of New Hampshire's premiere Wiffle ball league, as it stood after the 2007 season. The original ran on Rails 1.2 and
its database is gone. This is a read-only port to current Rails, with the data read back out of the Internet Archive's copies of
the pages. The 2008 source is the first commit.

```bash
bin/dev           # http://localhost:3023
bin/rails db:seed # reload the site's content
bin/ci
bin/deploy
```

## The data

`db/seeds/*.yml` is the site's content, and the database is only a cache of it: the image is built with a seeded SQLite file and
nothing writes to it. IDs are the original ones, so old links still work.

`bin/rails archive:import MAIL=<dir of .eml>` rebuilds those files from `archive/wayback`. The captures hold phone numbers and
emails, so they are gitignored, and `Archive::Scrubber` cleans everything on the way out. Without `MAIL`, comments and messages are left alone.
`photos.yml` is kept by hand.

`test/models/season_test.rb` holds the import to the totals the original site displayed. Known differences from it:

- **Runs allowed** is right here. The original only counted each team's last home and last away game.
- **Three July 7 games** were played by Busch League before We Got Game took over the franchise. Those stat lines were lost, so
  some We Got Game season totals are low. Shane Roberge's could be worked out from the standings; see `BUSCH_LEAGUE_LINE`.
- **Forum threads** mostly survive as titles only. Post dates are approximate, since pages only said "2 months ago".

Photos are by James Cusano, Laura DeRosa and Jordan McKible, who all agreed to their use here.
