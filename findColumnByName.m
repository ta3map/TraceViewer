function n = findColumnByName(T, str_in)

% load patients
% BloodPressure = [Systolic Diastolic];
% T = table(Gender,Age,Height,Weight,Smoker,BloodPressure);
%str_in = 'dd';
names = T.Properties.VariableNames;

for n = 1:numel(names)
   if strcmp(str_in, names{n})
       n;
       break
   end
end

if not(strcmp(str_in, names{n}))
    n = -1;
end