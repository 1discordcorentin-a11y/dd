-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__base.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r3 + 0)
			r2 = (r3 >= 0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.17000000178813934)
			r7 = (r2 and 1.0 or 0.0)
			r2 = fma(r5, 0.94117643965156883, 0)
			r8 = fma(r5, 0.94117643965156883, 0)
			r9 = fma(r5, 0.94117643965156883, 0)
			r5 = (r3 + (-0.17000000178813934))
			r10 = (r3 >= 0.33000001311302185)
			r11 = (r10 and 1.0 or 0.0)
			r10 = fma(r6, 0, 0)
			r12 = (0.0 - r7)
			r13 = fma(r6, r12, r6)
			r12 = (r3 + (-0.33000001311302185))
			r14 = fma(r6, 0, 0)
			r15 = fma(r6, 0, 0)
			r6 = (r3 >= 0.40999999642372131)
			r16 = (r6 and 1.0 or 0.0)
			r6 = fma(1.6249998253770295, r5, 0.15999999642372131)
			r17 = fma(r2, r13, r10)
			r2 = (0.0 - r11)
			r10 = fma(r7, r2, r7)
			r7 = fma(3.6250006519259381, r12, 0.41999998688697815)
			r2 = fma(3.6250006519259381, r12, 0.41999998688697815)
			r18 = fma(3.6250006519259381, r12, 0.41999998688697815)
			r12 = fma(r8, r13, r14)
			r14 = fma(1.6249998253770295, r5, 0.15999999642372131)
			r8 = fma(1.6249998253770295, r5, 0.15999999642372131)
			r5 = (0.0 - r16)
			r19 = fma(r11, r5, r11)
			r5 = (r3 + (-0.40999999642372131))
			r11 = fma(r6, r10, r17)
			r6 = fma(r9, r13, r15)
			r9 = (r3 >= 0.47999998927116394)
			r15 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.47999998927116394))
			r13 = fma(r14, r10, r12)
			r14 = fma(1.8571429787850018, r5, 0.70999997854232788)
			r12 = fma(r7, r19, r11)
			r7 = (r3 + (-0.57999998331069946))
			r11 = (0.0 - r15)
			r17 = fma(r16, r11, r16)
			r11 = fma(0.80000047683718667, r9, 0.8399999737739563)
			r16 = (r3 >= 0.57999998331069946)
			r20 = (r16 and 1.0 or 0.0)
			r16 = fma(r8, r10, r6)
			r8 = fma(1.8571429787850018, r5, 0.70999997854232788)
			r6 = fma(r2, r19, r13)
			r13 = fma(r14, r17, r12)
			r12 = (0.0 - r20)
			r14 = fma(r15, r12, r15)
			r12 = fma(r7, 0.2499997516473233, 0.92000001668930054)
			r15 = (r3 >= 0.69999998807907104)
			r2 = (r15 and 1.0 or 0.0)
			r15 = fma(1.8571429787850018, r5, 0.70999997854232788)
			r5 = fma(0.80000047683718667, r9, 0.8399999737739563)
			r10 = fma(r18, r19, r16)
			r19 = A.ScaleAttr[4]
			r16 = fma(r8, r17, r6)
			r6 = fma(r11, r14, r13)
			r11 = A.ScaleAttr[3]
			r13 = (0.0 - r2)
			r8 = fma(r20, r13, r20)
			r20 = (r3 + (-0.69999998807907104))
			r13 = fma(r7, 0.2499997516473233, 0.92000001668930054)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, 0.2499997516473233, 0.92000001668930054)
			r7 = A.ScaleAttr[2]
			r21 = fma(r5, r14, r16)
			r5 = fma(0.80000047683718667, r9, 0.8399999737739563)
			r9 = fma(r15, r17, r10)
			r15 = fma(r12, r8, r6)
			r12 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r17 = fma(0.16666669978035689, r20, 0.94999998807907104)
			r16 = (r1 + D[2][4])
			r1 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = (0.0 - r3)
			r25 = fma(r2, r24, r2)
			r24 = fma(0.16666669978035689, r20, 0.94999998807907104)
			r2 = fma(0.16666669978035689, r20, 0.94999998807907104)
			r20 = fma(r5, r14, r9)
			r9 = fma(r13, r8, r21)
			r21 = (r16 * r16)
			r13 = fma(r17, r25, r15)
			r15 = fma(r18, r8, r20)
			r20 = fma(r24, r25, r9)
			r24 = (r21 * 0)
			r21 = fma(r3, 1, r13)
			r13 = fma(r2, r25, r15)
			r2 = fma(r3, 1, r20)
			r20 = (r24 * 0.5)
			r25 = (r20 * 0)
			r20 = (r24 * 0.5)
			r15 = (r20 * (-1))
			r20 = (r4 * r21)
			r21 = (r24 * 0.5)
			r24 = (r21 * 0)
			r21 = fma(r16, r12, r25)
			r25 = fma(r3, 1, r13)
			r3 = (r2 * r7)
			K[7] = (r20 * D[3][2])
			r20 = fma(r16, r6, r15)
			r15 = fma(r21, r19, r1)
			r21 = (r25 * r11)
			K[8] = (r3 * D[3][3])
			r3 = fma(r16, r10, r24)
			r24 = fma(r20, r19, r22)
			r22 = (r15 * D[4][1])
			K[11] = (r21 * D[3][4])
			r21 = fma(r3, r19, r23)
			r3 = (r15 * D[5][1])
			r19 = fma(r24, D[4][2], r22)
			r22 = (r15 * D[6][1])
			r15 = fma(r24, D[5][2], r3)
			r3 = fma(r21, D[4][3], r19)
			r19 = fma(r24, D[6][2], r22)
			r22 = fma(r21, D[5][3], r15)
			K[9] = (r3 + D[4][4])
			r3 = fma(r21, D[6][3], r19)
			K[12] = (r22 + D[5][4])
			K[10] = (r3 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r6 = (K[7] * r8)
			r8 = (K[8] * r5)
			r5 = (r6 * W[12][1])
			r9 = (K[11] * r7)
			r7 = (r6 * W[13][1])
			r10 = fma(r8, W[12][2], r5)
			r5 = (r6 * W[14][1])
			r6 = fma(r8, W[13][2], r7)
			r7 = fma(r9, W[12][3], r10)
			r10 = fma(r8, W[14][2], r5)
			r8 = fma(r9, W[13][3], r6)
			r6 = (r7 + W[12][4])
			r7 = fma(r9, W[14][3], r10)
			r10 = (r8 + W[13][4])
			r8 = (r6 + K[9])
			r6 = (r7 + W[14][4])
			r7 = (r10 + K[12])
			r10 = (r8 * W[0][1])
			r9 = (r6 + K[10])
			r6 = (r8 * W[1][1])
			r5 = (r8 * W[2][1])
			r11 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[1][2], r6)
			r6 = fma(r7, W[2][2], r5)
			r5 = fma(r9, W[0][3], r11)
			r11 = fma(r9, W[1][3], r10)
			r10 = (r8 * W[3][1])
			r12 = (r5 + W[0][4])
			r5 = fma(r9, W[2][3], r6)
			r6 = (r11 + W[1][4])
			r11 = (r12 * W[7][1])
			r13 = (r12 * W[6][1])
			r12 = fma(r7, W[3][2], r10)
			r10 = (r5 + W[2][4])
			r5 = fma(r6, W[7][2], r11)
			r11 = fma(r6, W[6][2], r13)
			r13 = fma(r9, W[3][3], r12)
			r12 = (r10 + 0)
			r10 = (r8 * W[11][1])
			r6 = (r8 * W[8][1])
			r14 = (r8 * W[9][1])
			r8 = (r13 + W[3][4])
			r13 = fma(r12, W[7][3], r5)
			r5 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[8][2], r6)
			r6 = fma(r7, W[9][2], r14)
			r14 = fma(r12, W[6][3], r11)
			r11 = fma(r8, W[7][4], r13)
			r13 = fma(r9, W[11][3], r5)
			r5 = (1.0 / r11)
			r11 = fma(r9, W[8][3], r10)
			r10 = fma(r9, W[9][3], r6)
			r6 = fma(r8, W[6][4], r14)
			r14 = (r13 + W[11][4])
			r13 = (r6 * r5)
			r6 = (r11 + W[8][4])
			r11 = (r10 + W[9][4])
			r10 = (r13 * r14)
			r3 = r6
			r4 = r11
			r1 = r10
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

