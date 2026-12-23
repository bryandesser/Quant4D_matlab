classdef FigureExportAppTest < q4dtest.AppTestCase
    %FIGUREEXPORTAPPTEST  Annotated export: overlays, the analysis in the saved files, figure
    %   panels (Python: tests/integration/test_figure_export.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
            tc.showWindow(tc.App.ShowSaveWindow);
            tc.App.core.ExportApp.SaveDirectoryPath.Value = char(tc.TempDir);
            tc.App.core.images.Real = reshape(single(1:prod(tc.SCAN)), tc.SCAN);
            tc.App.core.SettingsApp.plot_image(tc.event(tc.App.UpdateImages), "Real");
            tc.App.core.ExportApp.SaveImageDPI.Value = 72;
        end
    end

    methods (Test)
        function controlsFollowTheAnnotatedChoice(tc)
            e = tc.App.core.ExportApp;
            tc.verifyNotEmpty(findobj(e.Save_Fig, "Tag", "AnnotatedExportBox"));
            e.SaveImagePNG.Value = true;
            e.SaveImageAnnotations.Value = false;
            e.enable_annotated_controls();
            tc.verifyEqual(string(e.OverlayLabel.Enable), "off");
            e.SaveImageAnnotations.Value = true;
            e.enable_annotated_controls();
            tc.verifyEqual(string(e.AnnotFormat.Enable), "on");
        end

        function labelFields(tc)
            f = tc.App.core.ExportApp.label_fields("Real");
            for name = ["image" "mode" "inner" "outer" "unit" "date" "mrad_per_px"]
                tc.verifyTrue(isfield(f, name), name);
            end
            tc.verifyEqual(f.mode, string(tc.App.Mode.Value));
        end

        function overlaysAreRemovedAfterSaving(tc)
            e = tc.App.core.ExportApp;
            ax = tc.App.core.image_axes.Real;
            n = numel(ax.Children);
            opts = struct("scale_bar", false, "wheel", true, "inset", true, "label", true, "template", "{mode}");
            c = e.add_overlays("Real", opts);
            tc.verifyNotEmpty(findobj(ax, "Tag", "ExportOverlay"));
            delete(c);
            tc.verifyEmpty(findobj(ax, "Tag", "ExportOverlay"));
            tc.verifyEqual(numel(ax.Children), n);
            f = fullfile(tc.TempDir, "annotated.png");
            e.save_annotated("Real", f, 72, opts);
            tc.verifyTrue(isfile(f));
            tc.verifyEqual(numel(ax.Children), n);
        end

        function scaleBarSettingIsRestored(tc)
            e = tc.App.core.ExportApp;
            box = tc.App.core.component("RealScaleBar");
            box.Value = false;
            c = e.add_overlays("Real", struct("scale_bar", true));
            delete(c);
            tc.verifyFalse(box.Value);
        end

        function vectorFormats(tc)
            e = tc.App.core.ExportApp;
            for fmt = ["svg" "pdf"]
                f = fullfile(tc.TempDir, "annotated." + fmt);
                e.save_annotated("Real", f, 72, struct("label", true, "template", "{image}"));
                tc.verifyTrue(isfile(f), fmt);
            end
        end

        function pngAndTiffCarryTheAnalysis(tc)
            e = tc.App.core.ExportApp;
            e.SaveTabGroup.SelectedTab = e.SaveImagesTab;
            e.SaveImageTIFF.Value = true;
            e.SaveImagePNG.Value = true;
            e.SaveImageAnnotations.Value = false;
            e.SaveImageList.Value = {'Real'};
            tc.uiPress(e.SaveExport);
            items = string(e.SaveImageList.Items);
            base = fullfile(tc.TempDir, items(string(e.SaveImageList.ItemsData) == "Real"));
            info = imfinfo(base + ".png");
            text = string({info.OtherText{:, 2}});
            keys = string({info.OtherText{:, 1}});
            state = jsondecode(char(text(keys == "Quant4D")));
            tc.verifyEqual(state.schema_version, 1);
            tc.verifyTrue(isfield(state, "annular"));
            tiff = imfinfo(base + ".tif");
            tc.verifyEqual(jsondecode(tiff.ImageDescription), state);
        end

        function panel(tc)
            e = tc.App.core.ExportApp;
            spec = struct("ids", ["Real" "Diffraction" "Nope"], "columns", 2, "dpi", 50);
            f = e.build_panel(spec);
            c = onCleanup(@() delete(f));
            tiles = findobj(f, "Type", "axes");
            tc.verifyNumElements(tiles, 2, "the missing image is left out");
            texts = string(get(findall(f, "Type", "text"), "String"));
            tc.verifyEqual(sort(texts(ismember(texts, ["a" "b"]))), ["a"; "b"]);
            path = fullfile(tc.TempDir, "panel.png");
            e.save_panel(path, spec);
            tc.verifyTrue(isfile(path));
            panel = e.last_panel();
            tc.verifyEqual(panel.columns, 2);
            tc.verifyError(@() e.build_panel(struct("ids", "Nope")), "Quant4D:panel");
        end

        function panelFollowsTheClickOrderWithLetters(tc)
            % feedback 2026-12-23: as Python, the list shows each selected image's panel letter
            e = tc.App.core.ExportApp;
            e.SaveImageList.Value = {'Real'};
            e.follow_panel_order();
            e.SaveImageList.Value = {'Diffraction', 'Real'};
            e.follow_panel_order();
            tc.verifyEqual(e.PanelOrder, ["Real" "Diffraction"]);
            labels = string(e.SaveImageList.Items);
            ids = string(e.SaveImageList.ItemsData);
            tc.verifyTrue(endsWith(labels(ids == "Real"), "(a)"));
            tc.verifyTrue(endsWith(labels(ids == "Diffraction"), "(b)"));
            e.SaveImageList.Value = {'Diffraction'};
            e.follow_panel_order();
            labels = string(e.SaveImageList.Items);
            tc.verifyTrue(endsWith(labels(ids == "Diffraction"), "(a)"));
            tc.verifyFalse(contains(labels(ids == "Real"), "("));
            tc.verifyEqual(quant4d.internal.panelLetter(27), "aa");
        end

        function panelOfColourImages(tc)
            % feedback 2026-12-23: an RGB image (CoM phase, colour wheel, masks) failed with
            % "Number of elements must not change"
            e = tc.App.core.ExportApp;
            imgd = tc.App.core.image_displays.Real;
            imgd.CData = repmat(rescale(double(imgd.CData)), 1, 1, 3);
            f = e.build_panel(struct("ids", "Real", "columns", 1, "dpi", 50));
            c = onCleanup(@() delete(f));
            tc.verifyNumElements(findobj(f, "Type", "axes"), 1);
        end

        function panelDialogStartsInTheChosenFormat(tc)
            % feedback 2026-12-23: PDF or SVG chosen, the dialog still started as PNG
            e = tc.App.core.ExportApp;
            e.SaveImageList.Value = {'Real'};
            for fmt = ["pdf" "svg"]
                e.AnnotFormat.Value = char(fmt);
                q4dtest.dialogs("reset");
                q4dtest.dialogs("activate");
                e.panel_dialog();                         % cancelled (no file queued)
                shown = q4dtest.dialogs("shown");
                put = shown([shown.kind] == "putfile");
                tc.assertNotEmpty(put);
                parts = split(string(put(end).message), "|");
                tc.verifyTrue(startsWith(parts(1), "*." + fmt), parts(1));
                tc.verifyTrue(endsWith(parts(2), "panel." + fmt), parts(2));
            end
            e.AnnotFormat.Value = 'png';
        end
    end
end
