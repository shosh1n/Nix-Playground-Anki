{ pkgs }:

(pkgs.yarn-berry_4.overrideAttrs (finalAttrs: oldAttrs: {
  version = "4.14.1";
  lockfileVersion = "9";

  src = pkgs.fetchFromGitHub {
    owner = "yarnpkg";
    repo = "berry";
    tag = "@yarnpkg/cli/4.14.1";
    hash = "sha256-0UnU5jRSUFMw+WowvXqYqaaN1ZbZAdLLJ6LPyuK6iCc=";
  };
}))
