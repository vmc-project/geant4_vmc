// The Virtual Monte Carlo examples
// For the licensing terms see geant4_vmc/LICENSE.

#include "Ex03dMCStack.h"

#include <iostream>

namespace {

int Push(Ex03dMCStack& stack, int parent, int pdg, int toBeDone = 1)
{
  int id = -1;
  stack.PushTrack(toBeDone, parent, pdg, 0., 0., 1., 1.,
    0., 0., 0., 0., 0., 0., 0., kPPrimary, id, 1., 0);
  return id;
}

bool Check(bool condition, const char* message)
{
  if (!condition) std::cerr << "FAIL: " << message << '\n';
  return condition;
}

} // namespace

int main()
{
  Ex03dMCStack stack;
  if (!Check(Push(stack, -1, 11) == 0, "first primary ID")) return 1;
  int id = -1;
  TParticle* primary = stack.PopNextTrack(id);
  if (!Check(id == 0 && primary, "pop first primary")) return 1;

  // Add enough secondaries to grow the storage repeatedly. Both a pointer
  // already returned to an engine and all queued pointers must remain valid.
  constexpr int nSecondaries = 8192;
  for (int i = 1; i <= nSecondaries; ++i) {
    if (!Check(Push(stack, 0, 22) == i, "secondary ID")) return 1;
  }
  if (!Check(primary == stack.GetParticle(0), "returned pointer survives growth"))
    return 1;
  if (!Check(primary->GetPdgCode() == 11 && primary->GetSecondMother() == 0,
        "primary properties survive growth")) return 1;
  if (!Check(stack.GetNtrack() == nSecondaries + 1 && stack.GetNprimary() == 1,
        "track and primary counts")) return 1;

  for (int i = nSecondaries; i > 0; --i) {
    TParticle* particle = stack.PopNextTrack(id);
    if (!Check(id == i && particle == stack.GetParticle(i),
          "queued pointer and LIFO track ID survive growth")) return 1;
    if (!Check(particle->GetPdgCode() == 22 &&
          stack.GetCurrentTrackNumber() == i &&
          stack.GetCurrentParentTrackNumber() == 0,
          "secondary properties and parent ID")) return 1;
  }
  if (!Check(stack.PopNextTrack(id) == nullptr && id == -1, "empty stack"))
    return 1;

  Push(stack, 0, 22, 0);
  if (!Check(stack.PopNextTrack(id) == nullptr, "untracked particle is not queued"))
    return 1;

  // An event can end with tracks still queued (for example after an abort).
  Push(stack, 0, 22);
  stack.Reset();
  if (!Check(stack.GetNtrack() == 0 && stack.GetNprimary() == 0 &&
        stack.GetCurrentTrackNumber() == -1 &&
        stack.PopNextTrack(id) == nullptr && id == -1,
        "reset clears particles and pending tracks")) return 1;
  if (!Check(Push(stack, -1, 13) == 0, "new event restarts track IDs")) return 1;
  TParticle* nextPrimary = stack.PopPrimaryForTracking(0);
  if (!Check(nextPrimary->GetPdgCode() == 13 &&
        stack.PopNextTrack(id) == nextPrimary && id == 0,
        "primary access after reset")) return 1;

  std::cout << "E03d stack pointer stability and reset checks passed.\n";
  return 0;
}
