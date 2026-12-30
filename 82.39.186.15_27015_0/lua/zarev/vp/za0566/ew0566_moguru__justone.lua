-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_moguru__justone.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r9)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r12 = (r2 > 0.0)
			r13 = D[10][2]
			r14 = r6
			r6 = r2
			r2 = r7
			r15 = r8
			if r10 then
				r16 = rsq(r7)
				r7 = r16
			else
				r7 = 0
			end
			r16 = mn(0.0, r4)
			r4 = r7
			if r11 then
				r7 = rsq(r8)
				r13 = r7
			end
			r7 = r13
			if (not r10) then
				r4 = 0
			end
			K[15] = r4
			if r12 then
				r8 = rsq(r9)
				r14 = r8
			end
			r8 = (r16 + (-0.0))
			r16 = clamp(r8, 0.0, 1.0)
			if r10 then
				r8 = (r4 * D[8][1])
				r9 = r8
			else
				r9 = 0
			end
			K[11] = r9
			if r10 then
				r9 = (r4 * D[9][1])
				K[14] = r9
			else
				K[14] = 0
			end
			if r11 then
				r9 = (r13 * D[8][2])
				r8 = r9
			else
				r8 = 0
			end
			K[7] = r8
			if r11 then
				r8 = (r13 * D[9][2])
				r9 = r8
			else
				r9 = 0
			end
			K[17] = r9
			if r10 then
				r9 = (r4 * D[10][1])
				K[15] = r9
			end
			r9 = (r16 + r5)
			if r11 then
				r16 = (r13 * D[10][2])
				r7 = r16
			end
			K[9] = r7
			if (not r10) then
				K[11] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r11) then
				K[17] = 0
			end
			if (not r11) then
				K[7] = 0
			end
			if r12 then
				r11 = (r14 * D[8][3])
				r6 = r11
			end
			K[20] = r6
			if r12 then
				r6 = (r14 * D[9][3])
				r2 = r6
			end
			K[13] = r2
			if r12 then
				r2 = (r14 * D[10][3])
				r15 = r2
			end
			K[18] = r15
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r12) then
				K[20] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = (r3 >= 0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.079999998211860657)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r14 = (r3 + (-0.079999998211860657))
			r6 = fma(r15, (-0.30000001192092896), 0.30000001192092896)
			r11 = fma(r15, (-0.30000001192092896), 0.30000001192092896)
			r10 = (r3 >= 0.15999999642372131)
			r7 = (r10 and 1.0 or 0.0)
			r10 = fma(r15, (-0.30000001192092896), 0.30000001192092896)
			r16 = (0.0 - r2)
			r13 = fma(r15, r16, r15)
			r15 = fma(r12, 4.9999998137354815, 0.30000001192092896)
			r16 = fma(r12, 4.9999998137354815, 0.30000001192092896)
			r5 = fma(r12, 4.9999998137354815, 0.30000001192092896)
			r12 = (r3 + (-0.15999999642372131))
			r4 = fma(2.0000003725290383, r14, 0.69999998807907104)
			r8 = fma(2.0000003725290383, r14, 0.69999998807907104)
			r17 = fma(2.0000003725290383, r14, 0.69999998807907104)
			r14 = A.ScaleAttr[3]
			r18 = (0.0 - r7)
			r19 = fma(r2, r18, r2)
			r2 = fma(r15, r13, r10)
			r10 = fma(r16, r13, r11)
			r16 = (r3 >= 0.27000001072883606)
			r11 = (r16 and 1.0 or 0.0)
			r16 = fma(1, r12, 0.86000001430511475)
			r15 = fma(1, r12, 0.86000001430511475)
			r18 = fma(r5, r13, r6)
			r5 = fma(r8, r19, r2)
			r2 = fma(1, r12, 0.86000001430511475)
			r12 = A.ScaleAttr[2]
			r8 = fma(r4, r19, r10)
			r10 = A.ScaleAttr[4]
			r4 = (r3 + (-0.27000001072883606))
			r6 = (r3 >= 0.38999998569488525)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r11)
			r20 = fma(r7, r6, r7)
			r6 = fma(r17, r19, r18)
			r19 = (r3 + (-0.38999998569488525))
			r18 = fma(r4, 0.24999981373544622, 0.97000002861022949)
			r17 = fma(r4, 0.24999981373544622, 0.97000002861022949)
			r7 = fma(r4, 0.24999981373544622, 0.97000002861022949)
			r4 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = fma(r2, r20, r8)
			r2 = fma(r16, r20, r5)
			r16 = (0.0 - r13)
			r5 = fma(r11, r16, r11)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r24 = (r1 + D[2][4])
			r1 = fma(r15, r20, r6)
			r6 = fma(r18, r5, r23)
			r18 = fma(r17, r5, r2)
			r17 = fma(r19, 0.081967133022516292, 1)
			r2 = (0.0 - r3)
			r23 = fma(r13, r2, r13)
			r2 = (r24 * r24)
			r13 = fma(r19, 0.081967133022516292, 1)
			r20 = fma(r19, 0.081967133022516292, 1)
			r19 = fma(r7, r5, r1)
			r5 = fma(r17, r23, r6)
			r17 = (r2 * 0)
			r2 = fma(r13, r23, r18)
			r13 = fma(r3, 1.0499999523162842, r5)
			r5 = (r17 * 0.5)
			r18 = (r5 * (-1))
			r5 = (r17 * 0.5)
			r6 = (r5 * 0)
			r5 = (r17 * 0.5)
			r17 = (r5 * 0)
			r5 = fma(r20, r23, r19)
			r23 = fma(r3, 1.0499999523162842, r2)
			r2 = fma(r24, r4, r17)
			r4 = (r9 * r13)
			r9 = fma(r24, r21, r18)
			r21 = fma(r3, 1.0499999523162842, r5)
			r5 = (r23 * r12)
			r23 = fma(r2, r10, r16)
			K[8] = (r4 * D[3][2])
			r4 = fma(r24, r22, r6)
			r22 = (r21 * r14)
			K[19] = (r5 * D[3][3])
			r5 = fma(r9, r10, r11)
			r11 = (r23 * D[4][1])
			r9 = fma(r4, r10, r8)
			K[21] = (r22 * D[3][4])
			r22 = (r23 * D[5][1])
			r10 = fma(r5, D[4][2], r11)
			r11 = (r23 * D[6][1])
			r23 = fma(r5, D[5][2], r22)
			r22 = fma(r9, D[4][3], r10)
			r10 = fma(r5, D[6][2], r11)
			r5 = fma(r9, D[5][3], r23)
			K[16] = (r22 + D[4][4])
			r22 = fma(r9, D[6][3], r10)
			K[10] = (r5 + D[5][4])
			K[12] = (r22 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[19] * r5)
			r5 = (r6 * K[11])
			r9 = (r6 * K[14])
			r10 = (K[21] * r7)
			r7 = fma(r8, K[7], r5)
			r5 = (r6 * K[15])
			r6 = fma(r8, K[17], r9)
			r9 = fma(r10, K[20], r7)
			r7 = fma(r8, K[9], r5)
			r5 = fma(r10, K[13], r6)
			r6 = (K[16] + r9)
			r9 = fma(r10, K[18], r7)
			r10 = (K[10] + r5)
			r5 = (r6 * W[11][1])
			r7 = (r6 * W[10][1])
			r8 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (K[12] + r9)
			r9 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r7)
			r7 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r11)
			r11 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[9][3], r7)
			r7 = fma(r6, W[8][3], r8)
			r6 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r5 + W[9][4])
			r5 = (r7 + W[8][4])
			r2 = r5
			r4 = r9
			r1 = r11
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

