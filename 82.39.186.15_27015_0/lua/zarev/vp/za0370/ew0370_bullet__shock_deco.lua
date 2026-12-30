-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__shock_deco.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = (r7 * (-0.11247471066569367))
			r19 = exp2(r18)
			r18 = fma((-12.826839130869992), r19, 12.826839130869992)
			r19 = (0.0 - r18)
			r18 = (r7 + r19)
			r19 = (r18 * 13.333335452609928)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = (r7 * (-0.11247471066569367))
			r7 = exp2(r18)
			r18 = fma(r7, (-13.333335452609928), 13.333335452609928)
			r7 = fma(r18, r5, r19)
			r19 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r21 = (r1 * (-0.11247471066569367))
			r18 = exp2(r21)
			r21 = fma((-12.826839130869992), r18, 12.826839130869992)
			r18 = (0.0 - r21)
			r21 = (r1 + r18)
			r18 = (r21 * 13.333335452609928)
			r21 = (r18 * 0)
			r18 = (r21 * 0)
			r22 = (r21 * (-1))
			r23 = (r21 * 0)
			r21 = (r1 * (-0.11247471066569367))
			r1 = exp2(r21)
			r21 = fma(r1, (-13.333335452609928), 13.333335452609928)
			r1 = fma(r21, r5, r18)
			r18 = fma(r21, r2, r22)
			r22 = fma(r21, r6, r23)
			r23 = r1
			r1 = r18
			r18 = r22
			if r11 then
				r11 = (r5 * r5)
				r22 = fma(r2, r2, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r6 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r23 = r6
				r1 = r11
				r18 = r5
			end
			r5 = (0.0 - r23)
			r23 = (r7 + r5)
			r5 = (0.0 - r1)
			r1 = (r19 + r5)
			r5 = (0.0 - r18)
			r18 = (r20 + r5)
			r5 = (r23 * r12)
			r11 = (r23 * r15)
			r6 = fma(r1, r13, r5)
			r5 = (r23 * r8)
			r23 = fma(r1, r16, r11)
			r11 = fma(r18, r14, r6)
			r6 = fma(r1, r9, r5)
			r5 = fma(r18, r17, r23)
			r23 = (0.0 + r11)
			r11 = fma(r18, r10, r6)
			r6 = (0.0 + r5)
			r5 = (r23 * r23)
			r18 = (0.0 + r11)
			r11 = fma(r6, r6, r5)
			r5 = fma(r18, r18, r11)
			r11 = sqrt(r5)
			r5 = (r3 >= 0)
			r1 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0.079999998211860657)
			r2 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r22 = fma(r1, (-1), 1)
			r21 = fma(r1, (-1), 1)
			r24 = (0.0 - r2)
			r25 = fma(r1, r24, r1)
			r1 = (r11 < 0.0010000000474974513)
			r11 = fma(8.8750006752088826, r5, 1)
			r24 = fma(8.8750006752088826, r5, 1)
			r5 = fma(r11, r25, r22)
			r22 = (r3 + (-0.079999998211860657))
			r11 = (r3 >= 0.15999999642372131)
			r26 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.15999999642372131))
			r27 = r23
			r23 = r6
			r6 = r18
			if r1 then
				r1 = (r7 * r8)
				r18 = (r7 * r15)
				r28 = (r7 * r12)
				r29 = fma(r19, r9, r1)
				r1 = fma(r19, r16, r18)
				r18 = fma(r19, r13, r28)
				r28 = fma(r20, r10, r29)
				r29 = fma(r20, r17, r1)
				r1 = fma(r20, r14, r18)
				r18 = (0.0 + r28)
				r28 = (0.0 + r29)
				r29 = (0.0 + r1)
				r27 = r29
				r23 = r28
				r6 = r18
			end
			r18 = (r27 * r27)
			r28 = fma(r24, r25, r21)
			r21 = (0.0 - r26)
			r25 = fma(r2, r21, r2)
			r21 = fma(5.7500006053596877, r22, 1.7100000381469727)
			r2 = fma(5.7500006053596877, r22, 1.7100000381469727)
			r22 = (r3 >= 0.27000001072883606)
			r24 = (r22 and 1.0 or 0.0)
			r22 = fma(r23, r23, r18)
			r18 = fma(2.909089923890297, r11, 2.1700000762939453)
			r29 = fma(2.909089923890297, r11, 2.1700000762939453)
			r11 = fma(r21, r25, r5)
			r21 = A.ScaleAttr[4]
			r5 = fma(r2, r25, r28)
			r28 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r1 = fma(r6, r6, r22)
			r22 = (r3 + (-0.27000001072883606))
			r30 = rsq(r1)
			r1 = (0.0 - r24)
			r31 = fma(r26, r1, r26)
			r26 = (r3 >= 0.54000002145767212)
			r1 = (r26 and 1.0 or 0.0)
			r26 = (r3 + (-0.54000002145767212))
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = fma(1.0370368898650806, r22, 2.4900000095367432)
			r33 = fma(r18, r31, r11)
			r11 = (0.0 - r1)
			r18 = fma(r24, r11, r24)
			r11 = A.ScaleAttr[2]
			r24 = fma(1.0370368898650806, r22, 2.4900000095367432)
			r22 = fma(r29, r31, r5)
			r5 = fma(r26, 0.50000006478766035, 2.7699999809265137)
			r31 = fma(r26, 0.50000006478766035, 2.7699999809265137)
			K[16] = (r30 * r23)
			r23 = fma(r32, r18, r33)
			r32 = (0.0 - r3)
			r33 = fma(r1, r32, r1)
			K[13] = (r30 * r6)
			r6 = fma(r24, r18, r22)
			K[17] = (r30 * r27)
			r30 = (0.0 - W[16][3])
			r27 = (K[16] * r30)
			r30 = fma(r5, r33, r23)
			r5 = (0.0 - W[16][1])
			r23 = (K[13] * r5)
			r5 = fma(r31, r33, r6)
			r6 = fma(r7, r21, r28)
			r7 = (0.0 - W[16][2])
			r28 = (0.0 - r27)
			r27 = fma(K[13], r7, r28)
			r7 = fma(r19, r21, r25)
			r25 = fma(r20, r21, r2)
			r21 = (0.0 - W[16][2])
			r20 = (K[17] * r21)
			r21 = (0.0 - W[16][3])
			r2 = (0.0 - r23)
			r23 = fma(K[17], r21, r2)
			r21 = fma(r3, 3, r5)
			r5 = (r27 * r27)
			r2 = fma(r3, 3, r30)
			r30 = (0.0 - W[16][1])
			r3 = (0.0 - r20)
			r20 = fma(K[16], r30, r3)
			r3 = (r6 * r8)
			r8 = (r21 * r11)
			r11 = A.EmtMat0Attr[4]
			r21 = fma(r23, r23, r5)
			r5 = (r6 * r15)
			r15 = (r6 * r12)
			r6 = (r4 * r2)
			r2 = fma(r7, r9, r3)
			r9 = A.EmtMat1Attr[4]
			r3 = fma(r20, r20, r21)
			r21 = rsq(r3)
			K[14] = (r8 * D[3][3])
			K[11] = (r6 * D[3][2])
			r6 = fma(r7, r16, r5)
			r16 = fma(r7, r13, r15)
			r15 = A.EmtMat2Attr[4]
			r7 = fma(r25, r10, r2)
			r2 = fma(r25, r17, r6)
			K[12] = (r27 * r21)
			r27 = fma(r25, r14, r16)
			K[9] = (r23 * r21)
			K[8] = (r27 + r11)
			K[7] = (r20 * r21)
			K[10] = (r2 + r9)
			K[15] = (r7 + r15)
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
			r5 = fma(0.5, 0.64999997615814209, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[14] * r5)
			r5 = (K[11] * r9)
			r9 = (K[17] * r8)
			r7 = (K[16] * r8)
			r6 = (K[13] * r8)
			r8 = fma(K[12], r5, r9)
			r9 = fma(K[9], r5, r7)
			r7 = (r8 + K[8])
			r8 = fma(K[7], r5, r6)
			r6 = (r9 + K[10])
			r9 = (0.0 + r7)
			r7 = (r8 + K[15])
			r8 = (0.0 + r6)
			r6 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r10 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = (0.0 + r7)
			r7 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[10][2], r5)
			r5 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r11 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r5)
			r5 = fma(r9, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r6 + W[9][4])
			r6 = (r5 + W[8][4])
			r3 = r6
			r2 = r7
			r1 = r11
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

