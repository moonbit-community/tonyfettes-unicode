# Keep exact byte counts for plotting without fetching a file per commit.
# The full runner output (including baseline estimates) stays in size/runs/.
$size[0] as $run | $timing[0].about as $commits |
if $run.schema != 1 or $run.about.head != $commits.head.commit or
    $run.about.base != $commits.base.commit or $run.about.head != $sha
then error("Expected a size comparison for the same head and parent as the timing run")
else
  ($run | {
    about: (.about + {head: $commits.head, base: $commits.base} | del(.dirty)),
    cases: (.cases | map_values(map_values({
      raw: [.base.raw, .head.raw],
      gzip: [.base.gzip, .head.gzip]
    })))
  }) as $entry |
  map(select(.about.head.commit != $sha)) + [$entry] |
  sort_by(.about.head.date)
end
