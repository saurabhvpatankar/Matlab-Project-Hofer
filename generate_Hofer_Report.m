%% ============================================================
%  Hofer Powertrain Project: E-Powertrain Thermal Coupling
%  Author: Saurabh Patankar
%  Output: Academic PDF Report with Figures & MATLAB Code (Toolbox-Free)
% =============================================================
clc; clear; close all;

import mlreportgen.dom.*;
import mlreportgen.report.*;

% === Initialize Report ===
r = Report('Saurabh_Patankar_Hofer_Powertrain_Thermal_Coupling_Report','pdf');

% --- A4 Portrait Layout ---
ps = PageSize;
ps.Width  = '21cm';
ps.Height = '29.7cm';
r.Layout.PageSize = ps;

%% === Title Page ===
tp = TitlePage;
tp.Title = 'MATLAB Simulation of Battery–Motor Thermal Coupling in E-Powertrain Systems';
tp.Author = 'Saurabh Patankar';
tp.Publisher = 'Technical Project Report';
add(r,tp);
add(r, TableOfContents);

%% === Abstract ===
ch1 = Chapter('Title','Abstract');
txt = ['This report presents a thermal coupling model between battery, inverter, and motor ' ...
       'within a shared cooling loop. Inspired by Hofer Powertrain''s integrated E-Powertrain design, ' ...
       'the simulation analyzes transient heat flow and energy balance using MATLAB.'];
add(ch1, Paragraph(txt));
add(r,ch1);

%% === Mathematical Model ===
ch2 = Chapter('Title','Mathematical Model');
p1 = Paragraph('The total thermal load in the E-Powertrain is expressed as:');
add(ch2,p1);
eq1 = Paragraph('$$\\dot{Q}_{total} = \\dot{Q}_{motor} + \\dot{Q}_{inverter} + \\dot{Q}_{battery}$$');
eq1.Style = {FontSize('12pt')};
add(ch2,eq1);

p2 = Paragraph(['Each component exchanges heat sequentially with the coolant, leading to a rise ' ...
                'in coolant temperature and cross-component thermal coupling. The governing equation ' ...
                'for each subsystem is modeled as:']);
add(ch2,p2);
eq2 = Paragraph('$$m c_p \\frac{dT}{dt} = \\dot{Q}_{gen} - \\dot{Q}_{cool}$$');
eq2.Style = {FontSize('12pt')};
add(ch2,eq2);
add(r,ch2);

%% === Simulation Results ===
ch3 = Chapter('Title','Simulation Results');
p3 = Paragraph('The following figures show simulated temperature rise and total system heat rejection:');
add(ch3,p3);

imgFiles = {'1.jpg','2.jpg','Hofer_Thermal_Balance.png'};
for i = 1:length(imgFiles)
    if isfile(imgFiles{i})
        im = Image(imgFiles{i});
        im.Width = '13cm'; im.Height = '8cm';
        add(ch3,im);
        add(ch3,Paragraph(['Figure ',num2str(i),'. Hofer Simulation Output ',num2str(i)]));
    else
        add(ch3,Paragraph([' Missing figure: ',imgFiles{i}]));
    end
end
add(r,ch3);

%% === MATLAB Code Appendix (Toolbox-Free Color Highlighting) ===
ch4 = Chapter('Title','Appendix: MATLAB Code');
add(ch4, Paragraph('Full MATLAB script used for this simulation:'));

codeFile = 'Hofer_EPowertrain_ThermalCoupling.m';
if isfile(codeFile)
    codeText = fileread(codeFile);
    codeLines = splitlines(codeText);

    for i = 1:length(codeLines)
        ln = strtrim(codeLines{i});
        % Simple color logic
        if startsWith(ln,'%')
            color = 'green';        % Comments
        elseif contains(ln,'for') || contains(ln,'if') || contains(ln,'end') ...
                || contains(ln,'function') || contains(ln,'=') || contains(ln,'while')
            color = 'blue';         % Keywords
        else
            color = 'black';        % Regular code
        end
        t = Text([ln newline]);
        t.Style = {FontFamily('Courier New'), Color(color)};
        add(ch4, Paragraph(t));
    end
else
    add(ch4, Paragraph('⚠MATLAB code file not found: Hofer_EPowertrain_ThermalCoupling.m'));
end
add(r,ch4);

%% === Close Report ===
close(r);
rptview(r.OutputPath);
disp(' Hofer Powertrain report generated successfully.');
