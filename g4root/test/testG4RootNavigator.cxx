// The Geant4 Virtual Monte Carlo package
// Copyright (C) 2026 Ivana Hrivnacova
// For the licensing terms see geant4_vmc/LICENSE.

// Check that TGeo world exits produce null Geant4 touchables and that
// later relocations restore the volume history. In Geant4 11.5 transportation
// relies on that history to stop tracks which have left the world.

#include "TG4RootDetectorConstruction.h"
#include "TG4RootNavigator.h"
#include "TGeoManager.h"
#include "TGeoMaterial.h"
#include "TGeoMedium.h"
#include "TGeoVolume.h"
#include "G4SystemOfUnits.hh"

#include <iostream>
#include <memory>

int main()
{
  auto geometry = new TGeoManager("probe", "world exit regression");
  auto material = new TGeoMaterial("Si", 28.0855, 14., 2.33);
  auto medium = new TGeoMedium("Si", 1, material);
  geometry->SetTopVolume(geometry->MakeBox("World", medium, 1., 1., 1.));
  geometry->CloseGeometry();
  TG4RootDetectorConstruction detector(geometry);
  detector.Construct();
  TG4RootNavigator navigator(&detector);
  G4ThreeVector direction(1., 0., 0.);
  int failures = 0;
  auto check = [&](bool ok, const char* message) {
    std::cout << (ok ? "PASS: " : "FAIL: ") << message << std::endl;
    if (!ok) ++failures;
  };
  navigator.LocateGlobalPointAndSetup({}, &direction, false, false);
  auto handle = navigator.CreateTouchableHistoryHandle();
  check(handle->GetVolume() != nullptr, "inside world has volume");
  G4double safety = 0.;
  G4double step = navigator.ComputeStep({}, direction, 100. * cm, safety);
  navigator.SetGeometricallyLimitedStep();
  navigator.LocateGlobalPointAndUpdateTouchableHandle(
    step * direction, direction, handle, true);
  check(handle->GetVolume() == nullptr, "world boundary crossing clears volume");
  check(navigator.CreateTouchableHistoryHandle()->GetVolume() == nullptr,
    "new handle outside world has null volume");
  navigator.LocateGlobalPointAndSetup({}, &direction, false, false);
  check(navigator.CreateTouchableHistoryHandle()->GetVolume() != nullptr,
    "relocation back inside restores volume");
  check(navigator.LocateGlobalPointAndSetup(
          {2. * cm, 0., 0.}, &direction, false, false) == nullptr,
    "absolute relocation outside returns null");
  check(navigator.CreateTouchableHistoryHandle()->GetVolume() == nullptr,
    "absolute relocation outside clears handle volume");
  navigator.LocateGlobalPointAndSetup({}, &direction, false, false);
  handle = navigator.CreateTouchableHistoryHandle();
  check(navigator.ResetHierarchyAndLocate(
          {2. * cm, 0., 0.}, direction, *handle()) == nullptr,
    "hierarchy relocation outside returns null");
  check(navigator.CreateTouchableHistoryHandle()->GetVolume() == nullptr,
    "hierarchy relocation outside clears handle volume");
  return failures ? 1 : 0;
}
