-- oink.industries
-- lua source: lua/zarev/vp/za0416/ew0416_bullet__dark.lua
local H = ...
local clamp = H.clamp
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r4 = sqrt(r6)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r5 = D[10][3]
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r10) then
				r12 = 0
			end
			K[20] = r12
			if r11 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r2 = 0
			end
			K[12] = r2
			if r4 then
				r6 = rsq(r9)
				r5 = r6
			end
			r6 = r5
			if r10 then
				r5 = (r12 * D[8][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r10 then
				r5 = (r12 * D[9][1])
				K[18] = r5
			else
				K[18] = 0
			end
			if r11 then
				r5 = (r2 * D[8][2])
				r9 = r5
			else
				r9 = 0
			end
			K[21] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r8 + r7)
			K[9] = r5
			if r10 then
				r10 = (r12 * D[10][1])
				K[20] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[12] = r10
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r11) then
				K[21] = 0
			end
			if (not r4) then
				r6 = 0
			end
			K[15] = r6
			if r4 then
				r11 = (r6 * D[8][3])
				K[17] = r11
			else
				K[17] = 0
			end
			if r4 then
				r11 = (r6 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r4 then
				r4 = (r6 * D[10][3])
				K[15] = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = (r3 >= 0)
			r6 = (r4 and 1.0 or 0.0)
			r4 = (r3 >= 0.18000000715255737)
			r11 = (r4 and 1.0 or 0.0)
			r4 = (r3 + 0)
			r10 = fma(r6, 0, 0)
			r2 = (r3 + (-0.18000000715255737))
			r12 = (r3 >= 0.31999999284744263)
			r5 = (r12 and 1.0 or 0.0)
			r12 = fma(r6, 0, 0)
			r7 = fma(r6, (-0.15000000596046448), 0.15000000596046448)
			r8 = (0.0 - r11)
			r13 = fma(r6, r8, r6)
			r6 = fma(r4, 2.9444443340654769, 0.15000000596046448)
			r8 = fma(r4, 4.5555553347976208, 0)
			r14 = fma(r4, 4.5555553347976208, 0)
			r4 = (r3 + (-0.31999999284744263))
			r15 = fma(4.0000004257475057, r2, 0.81999999284744263)
			r16 = fma(7.5000008514950123, r2, 0.68000000715255737)
			r17 = (0.0 - r5)
			r18 = fma(r11, r17, r11)
			r11 = fma(r6, r13, r7)
			r7 = fma(r8, r13, r12)
			r8 = (r3 >= 0.40999999642372131)
			r12 = (r8 and 1.0 or 0.0)
			r8 = fma(4.0000004257475057, r2, 0.81999999284744263)
			r2 = A.ScaleAttr[3]
			r6 = fma(4.6666673289404716, r4, 1.7300000190734863)
			r17 = fma(2.6666666666666665, r4, 1.3799999952316284)
			r19 = fma(r14, r13, r10)
			r10 = fma(r16, r18, r11)
			r16 = fma(2.6666666666666665, r4, 1.3799999952316284)
			r4 = A.ScaleAttr[2]
			r11 = fma(r15, r18, r7)
			r7 = A.ScaleAttr[4]
			r15 = (r3 + (-0.40999999642372131))
			r14 = (r3 >= 0.69999998807907104)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r12)
			r20 = fma(r5, r14, r5)
			r14 = fma(r8, r18, r19)
			r18 = (r3 + (-0.69999998807907104))
			r19 = fma(r15, 0.31034495161490055, 1.6200000047683716)
			r8 = fma(r15, 0.34482726727597002, 2.1500000953674316)
			r5 = fma(r15, 0.31034495161490055, 1.6200000047683716)
			r15 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = fma(r16, r20, r11)
			r16 = fma(r6, r20, r10)
			r10 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r24 = (0.0 - r13)
			r25 = fma(r12, r24, r12)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = (r1 + D[2][4])
			r1 = fma(r17, r20, r14)
			r14 = fma(r19, r25, r23)
			r19 = fma(r18, 0, 1.7100000381469727)
			r23 = fma(r8, r25, r16)
			r8 = (0.0 - r3)
			r16 = fma(r13, r8, r13)
			r8 = fma(r18, 0.033333300219643106, 2.25)
			r13 = fma(r5, r25, r1)
			r25 = fma(r18, 0, 1.7100000381469727)
			r18 = fma(r19, r16, r14)
			r19 = fma(r8, r16, r23)
			r8 = fma(r3, 1.7100000381469727, r18)
			r18 = (r24 * (-0.029146317580716615))
			r23 = exp2(r18)
			r18 = fma((-49.498363421199251), r23, 49.498363421199251)
			r23 = (0.0 - r18)
			r18 = (r24 + r23)
			r23 = (r18 * 50.000047683761295)
			r18 = (r23 * 0)
			r23 = (r18 * 0)
			r14 = (r18 * (-1))
			r5 = (r18 * 0)
			r18 = (r24 * (-0.029146317580716615))
			r24 = exp2(r18)
			r18 = fma(r24, (-50.000047683761295), 50.000047683761295)
			r24 = fma(r25, r16, r13)
			r25 = fma(r3, 2.2599999904632568, r19)
			r19 = (r9 * r8)
			r9 = fma(r18, r15, r23)
			r15 = fma(r3, 1.7100000381469727, r24)
			r24 = (r25 * r4)
			K[8] = (r19 * D[3][2])
			r19 = fma(r18, r21, r14)
			r21 = fma(r9, r7, r10)
			r9 = fma(r18, r22, r5)
			r22 = (r15 * r2)
			K[19] = (r24 * D[3][3])
			r24 = fma(r19, r7, r6)
			r6 = (r21 * D[4][1])
			r19 = fma(r9, r7, r11)
			K[14] = (r22 * D[3][4])
			r22 = (r21 * D[5][1])
			r9 = fma(r24, D[4][2], r6)
			r6 = (r21 * D[6][1])
			r21 = fma(r24, D[5][2], r22)
			r22 = fma(r19, D[4][3], r9)
			r9 = fma(r24, D[6][2], r6)
			r6 = fma(r19, D[5][3], r21)
			K[16] = (r22 + D[4][4])
			r22 = fma(r19, D[6][3], r9)
			K[10] = (r6 + D[5][4])
			K[11] = (r22 + D[6][4])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.80000001192092896, r6)
			r6 = (K[8] * r8)
			r8 = (K[19] * r5)
			r5 = (r6 * K[13])
			r9 = (K[14] * r7)
			r7 = (r6 * K[18])
			r10 = fma(r8, K[21], r5)
			r5 = (r6 * K[20])
			r6 = fma(r8, K[9], r7)
			r7 = fma(r9, K[17], r10)
			r10 = fma(r8, K[12], r5)
			r5 = fma(r9, K[7], r6)
			r6 = (K[16] + r7)
			r7 = fma(r9, K[15], r10)
			r9 = (K[10] + r5)
			r5 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r8 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = (K[11] + r7)
			r7 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r9 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r8)
			r6 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r3 = r5
			r2 = r7
			r1 = r9
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

