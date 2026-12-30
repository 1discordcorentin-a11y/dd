-- oink.industries
-- lua source: lua/zarev/vp/za0232/cmn_impact_tp08_00__shock.lua
local H = ...
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[12] = f2i(r4)
		else
			K[12] = 0
		end
		if (not K[5]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r1 < 0.0010000000474974513)
			r9 = ((-0.11247471066569367) * r7)
			r10 = exp2(r9)
			r9 = fma((-12.826839130869992), r10, 12.826839130869992)
			r10 = (0.0 - r9)
			r9 = (r10 + r7)
			r10 = (r9 * 13.333335452609928)
			r9 = (r10 * 0)
			r10 = (r9 * 0)
			r11 = (r9 * (-1))
			r12 = (r9 * 0)
			r9 = ((-0.11247471066569367) * r7)
			r7 = exp2(r9)
			r9 = fma(r7, (-13.333335452609928), 13.333335452609928)
			r7 = fma(r9, r2, r10)
			r10 = fma(r9, r5, r11)
			r11 = fma(r9, r6, r12)
			r9 = (r1 * (-0.11247471066569367))
			r12 = exp2(r9)
			r9 = fma((-12.826839130869992), r12, 12.826839130869992)
			r12 = (0.0 - r9)
			r9 = (r1 + r12)
			r12 = (r9 * 13.333335452609928)
			r9 = (r12 * 0)
			r12 = (r9 * 0)
			r13 = (r9 * (-1))
			r14 = (r9 * 0)
			r9 = (r1 * (-0.11247471066569367))
			r1 = exp2(r9)
			r9 = fma(r1, (-13.333335452609928), 13.333335452609928)
			r1 = fma(r9, r5, r13)
			r13 = fma(r9, r6, r14)
			r14 = fma(r9, r2, r12)
			r12 = r14
			r14 = r1
			r1 = r13
			if r8 then
				r8 = (r2 * r2)
				r13 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r13)
				r13 = rsq(r8)
				r8 = (r13 * r2)
				r2 = (r13 * r5)
				r5 = (r13 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r7)
				r8 = fma(r2, (-0.0010000000474974513), r10)
				r2 = fma(r5, (-0.0010000000474974513), r11)
				r12 = r6
				r14 = r8
				r1 = r2
			end
			r2 = (0.0 - r12)
			r12 = (r7 + r2)
			r2 = (0.0 - r14)
			r14 = (r10 + r2)
			r2 = (r12 * D[4][1])
			r8 = (r12 * D[6][1])
			r6 = (r12 * D[5][1])
			r12 = (0.0 - r1)
			r1 = (r11 + r12)
			r12 = fma(r14, D[4][2], r2)
			r2 = fma(r14, D[6][2], r8)
			r8 = fma(r14, D[5][2], r6)
			r14 = fma(r1, D[4][3], r12)
			r12 = fma(r1, D[6][3], r2)
			r2 = fma(r1, D[5][3], r8)
			r8 = (0.0 + r14)
			r14 = (0.0 + r2)
			r2 = (r8 * r8)
			r1 = (0.0 + r12)
			r12 = fma(r14, r14, r2)
			r2 = (r3 + 0)
			r6 = fma(r1, r1, r12)
			r12 = sqrt(r6)
			r6 = fma(r2, 8.8750006752088826, 1)
			r5 = fma(r2, 8.8750006752088826, 1)
			r2 = A.ScaleAttr[4]
			r13 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r16 = (r3 >= 0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r3 >= 0.079999998211860657)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.079999998211860657))
			r19 = (r12 < 0.0010000000474974513)
			r12 = (r3 + (-0.15999999642372131))
			r20 = (r3 >= 0.15999999642372131)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r17, (-1), 1)
			r22 = fma(r17, (-1), 1)
			r23 = (0.0 - r18)
			r24 = fma(r17, r23, r17)
			r17 = fma(5.7500006053596877, r16, 1.7100000381469727)
			r23 = fma(5.7500006053596877, r16, 1.7100000381469727)
			r16 = (0.0 - r21)
			r25 = fma(r18, r16, r18)
			r16 = (r3 + (-0.27000001072883606))
			r18 = (r3 >= 0.27000001072883606)
			r26 = (r18 and 1.0 or 0.0)
			r18 = fma(r6, r24, r20)
			r20 = fma(r5, r24, r22)
			r5 = fma(2.909089923890297, r12, 2.1700000762939453)
			r22 = fma(2.909089923890297, r12, 2.1700000762939453)
			r12 = fma(1.0370368898650806, r16, 2.4900000095367432)
			r24 = fma(1.0370368898650806, r16, 2.4900000095367432)
			r16 = fma(r17, r25, r18)
			r18 = fma(r23, r25, r20)
			r20 = (0.0 - r26)
			r23 = fma(r21, r20, r21)
			r20 = (r3 >= 0.54000002145767212)
			r21 = (r20 and 1.0 or 0.0)
			r20 = r8
			r8 = r14
			r14 = r1
			if r19 then
				r19 = (r7 * D[6][1])
				r1 = (r7 * D[5][1])
				r25 = (r7 * D[4][1])
				r17 = fma(r10, D[6][2], r19)
				r19 = fma(r10, D[5][2], r1)
				r1 = fma(r10, D[4][2], r25)
				r25 = fma(r11, D[6][3], r17)
				r17 = fma(r11, D[5][3], r19)
				r19 = fma(r11, D[4][3], r1)
				r1 = (0.0 + r25)
				r25 = (0.0 + r17)
				r17 = (0.0 + r19)
				r20 = r17
				r8 = r25
				r14 = r1
			end
			r1 = (r20 * r20)
			r25 = fma(r7, r2, r13)
			r7 = fma(r10, r2, r9)
			r9 = fma(r5, r23, r16)
			r16 = fma(r11, r2, r15)
			r15 = A.ScaleAttr[2]
			r2 = (r3 >= 1)
			r11 = (r2 and 1.0 or 0.0)
			r2 = fma(r8, r8, r1)
			r1 = (r25 * D[4][1])
			r5 = (r3 + (-0.54000002145767212))
			r3 = (r25 * D[5][1])
			r10 = (0.0 - r21)
			r13 = fma(r26, r10, r26)
			r10 = fma(r22, r23, r18)
			r22 = fma(r14, r14, r2)
			r2 = fma(r7, D[4][2], r1)
			r1 = rsq(r22)
			r22 = fma(0.50000006478766035, r5, 2.7699999809265137)
			r18 = fma(0.50000006478766035, r5, 2.7699999809265137)
			r5 = fma(r7, D[5][2], r3)
			r3 = (0.0 - r11)
			r23 = fma(r21, r3, r21)
			r3 = fma(r24, r13, r10)
			r24 = fma(r16, D[4][3], r2)
			r2 = (r25 * D[6][1])
			r25 = fma(r12, r13, r9)
			r13 = fma(r16, D[5][3], r5)
			r5 = fma(r18, r23, r3)
			K[9] = (r24 + D[4][4])
			K[6] = (r1 * r8)
			K[18] = (r1 * r14)
			r14 = fma(r7, D[6][2], r2)
			K[7] = (r1 * r20)
			r20 = fma(r22, r23, r25)
			r22 = fma(r11, 3, r5)
			r5 = (0.0 - W[16][3])
			r23 = (K[6] * r5)
			r5 = (0.0 - W[16][1])
			r25 = (K[18] * r5)
			K[10] = (r13 + D[5][4])
			r13 = (0.0 - W[17][1])
			r5 = (K[9] + r13)
			r13 = fma(r16, D[6][3], r14)
			r14 = (0.0 - W[16][2])
			r16 = (K[7] * r14)
			r14 = (0.0 - W[16][2])
			r1 = (0.0 - r23)
			r23 = fma(K[18], r14, r1)
			r1 = (0.0 - W[16][3])
			r14 = (0.0 - r25)
			r25 = fma(K[7], r1, r14)
			r14 = (0.0 - W[17][2])
			r1 = (K[10] + r14)
			r14 = (r5 * r5)
			r5 = (r22 * r15)
			K[11] = (r13 + D[6][4])
			r13 = (r23 * r23)
			r22 = (0.0 - W[16][1])
			r15 = (0.0 - r16)
			r16 = fma(K[6], r22, r15)
			r22 = fma(r11, 3, r20)
			r11 = fma(r1, r1, r14)
			K[17] = (r5 * D[3][3])
			r5 = (0.0 - W[17][3])
			r14 = (K[11] + r5)
			r5 = fma(r25, r25, r13)
			r13 = (r4 * r22)
			r4 = fma(r14, r14, r11)
			r11 = fma(r16, r16, r5)
			r5 = sqrt(r4)
			r4 = rsq(r11)
			K[8] = (r13 * D[3][2])
			K[13] = (r23 * r4)
			r23 = mn(r5, 4)
			K[15] = (r25 * r4)
			K[16] = (r16 * r4)
			K[14] = (r23 * 0.25)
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
		if K[4] then
			r1 = i2f(K[12])
		end
		if (not K[5]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0.89999997615814209, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[17] * r5)
			r5 = (K[7] * r8)
			r7 = (K[8] * r9)
			r9 = (K[6] * r8)
			r6 = (K[18] * r8)
			r8 = fma(r7, K[13], r5)
			r5 = fma(r7, K[15], r9)
			r9 = fma(r7, K[16], r6)
			r7 = (0.0 + r8)
			r8 = (0.0 + r5)
			r5 = (0.0 + r9)
			r9 = fma(K[14], r7, K[9])
			r7 = fma(K[14], r8, K[10])
			r8 = fma(K[14], r5, K[11])
			r5 = (r9 * W[11][1])
			r6 = (r9 * W[10][1])
			r10 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r7, W[11][2], r5)
			r5 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[9][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r7 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r5)
			r5 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r10)
			r10 = (r7 + W[11][4])
			r7 = (r9 + W[10][4])
			r9 = (r5 + W[9][4])
			r5 = (r6 + W[8][4])
			r2 = r5
			r3 = r9
			r1 = r7
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

