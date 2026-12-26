'use strict';
// This reports eligibility for review. It cannot close issues, create a tag or publish a release.
const {execFileSync} = require('node:child_process');
const query = `query {
  repository(owner:"LML-Studio", name:"Pingfist") {
    issues(states:[OPEN], first:100, orderBy:{field:CREATED_AT,direction:ASC}) {
      totalCount
      nodes { number title }
    }
  }
}`;
function assess(response) {
  const open = response?.data?.repository?.issues;
  if (response?.errors?.length || !Number.isSafeInteger(open?.totalCount) || open.totalCount<0 ||
      !Array.isArray(open.nodes) || open.nodes.length!==Math.min(open.totalCount,100)) {
    throw new Error('Cannot confirm the open issue count. Review blocked.');
  }
  return open;
}
if (require.main===module) {
  const response = execFileSync('gh',['api','graphql','-f','query='+query],{encoding:'utf8',timeout:30000});
  const open = assess(JSON.parse(response));
  if (open.totalCount) {
    console.error('RC blocked by',open.totalCount,'open issues. Showing the first',open.nodes.length);
    for (const issue of open.nodes) console.error('Issue #'+issue.number,issue.title);
    process.exitCode=1;
  } else {
    console.log('No open issues. Review the exact revision and field evidence with the owner before promoting.');
  }
}
module.exports = assess;
