bool validateEmail(String email) {
  return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
      .hasMatch(email);
}

String? validatePassword(String password) {
  if (password.isEmpty) return "Password is required";
  if (password.length < 6) {
    return "Password must be at least 6 characters";
  }
  return null;
}