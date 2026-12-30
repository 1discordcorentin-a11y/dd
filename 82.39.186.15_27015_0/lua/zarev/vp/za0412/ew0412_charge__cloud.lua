-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__cloud.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if (not r10) then
				r4 = 0
			end
			K[18] = r4
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[21] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r4 * D[8][1])
				K[20] = r6
			else
				K[20] = 0
			end
			if r10 then
				r6 = (r4 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[14] = r6
			else
				K[14] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[19] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r4 * D[10][1])
				K[18] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[21] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[19] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = (r3 + 0)
			r11 = (r3 + (-0.33000001311302185))
			r5 = (r3 + (-0.17000000178813934))
			r7 = fma(r2, 0.94117643965156883, 0)
			r10 = fma(r2, 0.94117643965156883, 0)
			r4 = fma(r2, 0.94117643965156883, 0)
			r2 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r9 = fma(1.6249998253770295, r5, 0.15999999642372131)
			r6 = fma(1.6249998253770295, r5, 0.15999999642372131)
			r12 = fma(1.6249998253770295, r5, 0.15999999642372131)
			r5 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r13 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r11 = (r3 + (-0.57999998331069946))
			r14 = (r3 + (-0.47999998927116394))
			r15 = fma(r11, 0.2499997516473233, 0.92000001668930054)
			r16 = fma(r11, 0.2499997516473233, 0.92000001668930054)
			r17 = fma(r11, 0.2499997516473233, 0.92000001668930054)
			r11 = (r3 + (-0.69999998807907104))
			r18 = fma(0.80000047683718667, r14, 0.8399999737739563)
			r19 = fma(0.80000047683718667, r14, 0.8399999737739563)
			r20 = fma(0.80000047683718667, r14, 0.8399999737739563)
			r14 = (r3 >= 0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = fma(0.16666669978035689, r11, 0.94999998807907104)
			r22 = (r3 >= 0.17000000178813934)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0.16666669978035689, r11, 0.94999998807907104)
			r24 = fma(0.16666669978035689, r11, 0.94999998807907104)
			r11 = fma(r21, 0, 0)
			r25 = fma(r21, 0, 0)
			r26 = (0.0 - r23)
			r27 = fma(r21, r26, r21)
			r26 = fma(r7, r27, r11)
			r7 = fma(r10, r27, r25)
			r10 = (r3 + (-0.40999999642372131))
			r25 = fma(r21, 0, 0)
			r21 = (r3 >= 0.33000001311302185)
			r11 = (r21 and 1.0 or 0.0)
			r21 = fma(1.8571429787850018, r10, 0.70999997854232788)
			r28 = fma(1.8571429787850018, r10, 0.70999997854232788)
			r29 = fma(1.8571429787850018, r10, 0.70999997854232788)
			r10 = (r3 >= 0.40999999642372131)
			r30 = (r10 and 1.0 or 0.0)
			r10 = fma(r4, r27, r25)
			r4 = (0.0 - r11)
			r25 = fma(r23, r4, r23)
			r4 = (0.0 - r30)
			r23 = fma(r11, r4, r11)
			r11 = (r3 >= 0.47999998927116394)
			r4 = (r11 and 1.0 or 0.0)
			r11 = fma(r9, r25, r26)
			r9 = fma(r6, r25, r7)
			r7 = fma(r12, r25, r10)
			r10 = fma(r2, r23, r11)
			r2 = fma(r5, r23, r9)
			r5 = fma(r13, r23, r7)
			r7 = (r1 + D[2][4])
			r1 = A.ScaleAttr[4]
			r13 = (0.0 - r4)
			r23 = fma(r30, r13, r30)
			r30 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r11 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r6 = (r7 * r7)
			r26 = (r3 >= 0.57999998331069946)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r21, r23, r10)
			r21 = fma(r28, r23, r2)
			r2 = fma(r29, r23, r5)
			r23 = (r6 * 0)
			r6 = (0.0 - r27)
			r5 = fma(r4, r6, r4)
			r4 = (r23 * 0.5)
			r6 = (r4 * (-1))
			r4 = (r23 * 0.5)
			r29 = (r4 * 0)
			r4 = (r23 * 0.5)
			r23 = (r4 * 0)
			r4 = (r3 >= 0.69999998807907104)
			r28 = (r4 and 1.0 or 0.0)
			r4 = fma(r18, r5, r26)
			r18 = fma(r20, r5, r2)
			r2 = fma(r19, r5, r21)
			r5 = (0.0 - r28)
			r21 = fma(r27, r5, r27)
			r27 = fma(r7, r12, r29)
			r29 = fma(r7, r11, r23)
			r23 = fma(r7, r25, r6)
			r6 = fma(r15, r21, r4)
			r4 = fma(r16, r21, r2)
			r16 = fma(r17, r21, r18)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r29, r1, r30)
			r30 = fma(r23, r1, r13)
			r13 = fma(r27, r1, r9)
			r9 = (0.0 - r3)
			r1 = fma(r28, r9, r28)
			r9 = fma(r24, r1, r16)
			r16 = A.ScaleAttr[2]
			r24 = fma(r22, r1, r4)
			r4 = fma(r14, r1, r6)
			r6 = fma(r3, 1, r4)
			r4 = fma(r3, 1, r24)
			r24 = fma(r3, 1, r9)
			r9 = (r17 * D[6][1])
			r3 = (r17 * D[5][1])
			r14 = (r17 * D[4][1])
			r17 = A.ScaleAttr[3]
			r1 = fma(r30, D[6][2], r9)
			r9 = fma(r30, D[5][2], r3)
			r3 = fma(r30, D[4][2], r14)
			r14 = fma(r13, D[6][3], r1)
			r1 = fma(r13, D[5][3], r9)
			r9 = (r8 * r6)
			r8 = (r4 * r16)
			K[17] = (r9 * D[3][2])
			K[11] = (r8 * D[3][3])
			r8 = (r24 * r17)
			K[12] = (r8 * D[3][4])
			r8 = fma(r13, D[4][3], r3)
			K[16] = (r8 + D[4][4])
			K[15] = (r14 + D[6][4])
			K[10] = (r1 + D[5][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r8)
			r8 = (K[11] * r5)
			r5 = (r6 * K[18])
			r9 = (r6 * K[20])
			r10 = (r6 * K[8])
			r6 = fma(r8, K[14], r9)
			r9 = fma(r8, K[7], r10)
			r10 = (K[12] * r7)
			r7 = fma(r8, K[21], r5)
			r5 = fma(r10, K[9], r7)
			r7 = fma(r10, K[13], r9)
			r9 = fma(r10, K[19], r6)
			r10 = (K[16] + r9)
			r9 = (K[15] + r5)
			r5 = (K[10] + r7)
			r7 = (r10 * W[10][1])
			r6 = (r10 * W[8][1])
			r8 = (r10 * W[11][1])
			r11 = (r10 * W[9][1])
			r10 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[8][2], r6)
			r6 = fma(r5, W[11][2], r8)
			r8 = fma(r5, W[9][2], r11)
			r5 = fma(r9, W[8][3], r7)
			r7 = fma(r9, W[10][3], r10)
			r10 = fma(r9, W[11][3], r6)
			r6 = fma(r9, W[9][3], r8)
			r9 = (r5 + W[8][4])
			r5 = (r7 + W[10][4])
			r7 = (r10 + W[11][4])
			r10 = (r6 + W[9][4])
			r3 = r9
			r4 = r10
			r1 = r5
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

