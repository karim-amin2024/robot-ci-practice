import uuid
import secrets

from robot.api.deco import keyword, library


@library(scope="GLOBAL")
class AuthLibrary:
    """Helper keywords for authentication tests."""

    @keyword("Generate Test Password")
    def generate_password(self, length: int = 10) -> str:
      """Return a unique password such as ``Drmhze6EPcv0fN_81Bj-nA``"""
      return f"{secrets.token_urlsafe(length)}"
    
    @keyword("Generate Test User")
    def generate_test_user(self, prefix: str = "user") -> str:
        """Return a unique username such as ``user_3f9a1c2b``.

        Uses a short UUID so parallel test runs never collide.
        """
        return f"{prefix}_{uuid.uuid4().hex[:8]}"