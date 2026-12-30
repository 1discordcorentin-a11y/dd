-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_attack__shock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			K[15] = W[18][2]
		else
			K[15] = 0
		end
		if K[5] then
			r2 = (K[15] * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r4 = A.ScaleAttr[1]
			r5 = mn(0.0, r2)
			r2 = (r5 + (-0.0))
			r5 = clamp(r2, 0.0, 1.0)
			r2 = (r5 + r4)
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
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
			r18 = ((-0.11247471066569367) * r7)
			r19 = exp2(r18)
			r18 = fma((-12.826839130869992), r19, 12.826839130869992)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 13.333335452609928)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.11247471066569367) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-13.333335452609928), 13.333335452609928)
			r7 = fma(r18, r4, r19)
			r19 = fma(r18, r5, r20)
			r20 = fma(r18, r6, r21)
			r18 = (r1 * (-0.11247471066569367))
			r21 = exp2(r18)
			r18 = fma((-12.826839130869992), r21, 12.826839130869992)
			r21 = (0.0 - r18)
			r18 = (r1 + r21)
			r21 = (r18 * 13.333335452609928)
			r18 = (r21 * 0)
			r21 = (r18 * 0)
			r22 = (r18 * (-1))
			r23 = (r18 * 0)
			r18 = (r1 * (-0.11247471066569367))
			r1 = exp2(r18)
			r18 = fma(r1, (-13.333335452609928), 13.333335452609928)
			r1 = fma(r18, r5, r22)
			r22 = fma(r18, r6, r23)
			r23 = fma(r18, r4, r21)
			r18 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r4 * r4)
				r22 = fma(r5, r5, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r4)
				r4 = (r22 * r5)
				r5 = (r22 * r6)
				r22 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r4, (-0.0010000000474974513), r19)
				r4 = fma(r5, (-0.0010000000474974513), r20)
				r18 = r22
				r23 = r11
				r1 = r4
			end
			r4 = (0.0 - r18)
			r18 = (r7 + r4)
			r4 = (0.0 - r23)
			r23 = (r19 + r4)
			r4 = (0.0 - r1)
			r1 = (r20 + r4)
			r4 = (r18 * r12)
			r11 = (r18 * r15)
			r22 = fma(r23, r13, r4)
			r4 = (r18 * r8)
			r18 = fma(r23, r16, r11)
			r11 = fma(r1, r14, r22)
			r22 = fma(r23, r9, r4)
			r4 = fma(r1, r17, r18)
			r18 = (0.0 + r11)
			r11 = fma(r1, r10, r22)
			r1 = (0.0 + r4)
			r4 = (r18 * r18)
			r22 = (0.0 + r11)
			r11 = (r3 + 0)
			r23 = (r3 + (-0.079999998211860657))
			r5 = fma(r1, r1, r4)
			r4 = fma(r22, r22, r5)
			r5 = sqrt(r4)
			r4 = (r5 < 0.0010000000474974513)
			r5 = fma(r11, 8.8750006752088826, 1)
			r6 = fma(r11, 8.8750006752088826, 1)
			r11 = (r3 >= 0.15999999642372131)
			r21 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0)
			r24 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.079999998211860657)
			r25 = (r11 and 1.0 or 0.0)
			r11 = fma(r24, (-1), 1)
			r26 = fma(r24, (-1), 1)
			r27 = (0.0 - r25)
			r28 = fma(r24, r27, r24)
			r27 = r18
			r18 = r1
			r1 = r22
			if r4 then
				r4 = (r7 * r8)
				r22 = (r7 * r15)
				r24 = (r7 * r12)
				r29 = fma(r19, r9, r4)
				r4 = fma(r19, r16, r22)
				r22 = fma(r19, r13, r24)
				r24 = fma(r20, r10, r29)
				r29 = fma(r20, r17, r4)
				r4 = fma(r20, r14, r22)
				r22 = (0.0 + r24)
				r24 = (0.0 + r29)
				r29 = (0.0 + r4)
				r27 = r29
				r18 = r24
				r1 = r22
			end
			r22 = (r27 * r27)
			r24 = fma(5.7500006053596877, r23, 1.7100000381469727)
			r29 = fma(5.7500006053596877, r23, 1.7100000381469727)
			r23 = (r3 + (-0.15999999642372131))
			r4 = fma(r5, r28, r11)
			r5 = (r3 >= 0.27000001072883606)
			r11 = (r5 and 1.0 or 0.0)
			r5 = fma(r18, r18, r22)
			r22 = (0.0 - r21)
			r30 = fma(r25, r22, r25)
			r25 = fma(r6, r28, r26)
			r28 = (r3 + (-0.27000001072883606))
			r26 = fma(2.909089923890297, r23, 2.1700000762939453)
			r6 = (0.0 - r11)
			r22 = fma(r21, r6, r21)
			r21 = fma(r1, r1, r5)
			r5 = fma(r24, r30, r4)
			r24 = rsq(r21)
			r21 = fma(2.909089923890297, r23, 2.1700000762939453)
			r23 = A.ScaleAttr[4]
			r4 = fma(r29, r30, r25)
			r29 = fma(1.0370368898650806, r28, 2.4900000095367432)
			r25 = (r3 >= 0.54000002145767212)
			r30 = (r25 and 1.0 or 0.0)
			r25 = fma(1.0370368898650806, r28, 2.4900000095367432)
			r28 = fma(r26, r22, r5)
			r26 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r31 = (r3 + (-0.54000002145767212))
			r32 = fma(r21, r22, r4)
			r4 = (0.0 - r30)
			r22 = fma(r11, r4, r11)
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = A.ScaleAttr[2]
			K[17] = (r24 * r18)
			r18 = fma(0.50000006478766035, r31, 2.7699999809265137)
			r11 = fma(0.50000006478766035, r31, 2.7699999809265137)
			K[16] = (r24 * r1)
			r1 = fma(r25, r22, r32)
			r32 = (0.0 - r3)
			r25 = fma(r30, r32, r30)
			r32 = (0.0 - W[16][3])
			r30 = (K[17] * r32)
			K[13] = (r24 * r27)
			r27 = fma(r29, r22, r28)
			r28 = (0.0 - W[16][1])
			r22 = (K[16] * r28)
			r28 = fma(r11, r25, r1)
			r11 = (0.0 - W[16][2])
			r1 = (0.0 - r30)
			r30 = fma(K[16], r11, r1)
			r1 = (0.0 - W[16][2])
			r11 = (K[13] * r1)
			r1 = fma(r18, r25, r27)
			r25 = (0.0 - W[16][3])
			r18 = (0.0 - r22)
			r22 = fma(K[13], r25, r18)
			r18 = fma(r3, 3, r28)
			r28 = (r30 * r30)
			r25 = fma(r7, r23, r26)
			r26 = A.EmtMat0Attr[4]
			r7 = (0.0 - W[16][1])
			r27 = (0.0 - r11)
			r11 = fma(K[17], r7, r27)
			r27 = fma(r3, 3, r1)
			r3 = fma(r19, r23, r5)
			r5 = (r18 * r4)
			r18 = A.EmtMat1Attr[4]
			r4 = fma(r22, r22, r28)
			r28 = (r25 * r12)
			r12 = (r2 * r27)
			r27 = fma(r20, r23, r6)
			r6 = A.EmtMat2Attr[4]
			K[12] = (r5 * D[3][3])
			r5 = fma(r11, r11, r4)
			r4 = fma(r3, r13, r28)
			r28 = rsq(r5)
			r5 = (r25 * r15)
			K[9] = (r12 * D[3][2])
			r12 = (r25 * r8)
			r8 = fma(r27, r14, r4)
			r14 = fma(r3, r16, r5)
			r16 = fma(r3, r9, r12)
			K[10] = (r8 + r26)
			K[11] = (r30 * r28)
			r30 = fma(r27, r17, r14)
			K[8] = (r22 * r28)
			r22 = fma(r27, r10, r16)
			K[18] = (r11 * r28)
			K[7] = (r30 + r18)
			K[14] = (r22 + r6)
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
		r5 = K[15]
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r6 = i2f(vid)
			r7 = band(f2i(r6), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r6), 2)
			r9 = (r7 ~= 0)
			r7 = r6
			if r8 then
				r5 = 0.5
			end
			r6 = r5
			if r9 then
				r7 = 0.5
			end
			r5 = r7
			if (not r8) then
				r6 = (-0.5)
			end
			if (not r9) then
				r5 = (-0.5)
			end
			r9 = fma(0.5, 0.69999998807907104, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r9)
			r9 = (K[9] * r5)
			r5 = (r6 * K[13])
			r8 = (r6 * K[17])
			r7 = (r6 * K[16])
			r6 = fma(r9, K[11], r5)
			r5 = fma(r9, K[8], r8)
			r8 = (r6 + K[10])
			r6 = fma(r9, K[18], r7)
			r9 = (r5 + K[7])
			r5 = (0.0 + r8)
			r8 = (r6 + K[14])
			r6 = (0.0 + r9)
			r9 = (r5 * W[0][1])
			r7 = (0.0 + r8)
			r8 = (r5 * W[1][1])
			r10 = (r5 * W[2][1])
			r11 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r10)
			r10 = (r5 * W[3][1])
			r12 = fma(r7, W[0][3], r11)
			r11 = fma(r7, W[1][3], r9)
			r9 = fma(r7, W[2][3], r8)
			r8 = fma(r6, W[3][2], r10)
			r10 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r9 + W[2][4])
			r9 = (r10 * W[7][1])
			r13 = fma(r7, W[3][3], r8)
			r8 = (r11 + 0.10000000149011612)
			r11 = fma(r12, W[7][2], r9)
			r9 = (r10 * W[6][1])
			r10 = (r13 + W[3][4])
			r13 = fma(r8, W[7][3], r11)
			r11 = fma(r12, W[6][2], r9)
			r12 = (r5 * W[11][1])
			r9 = (r5 * W[9][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r10, W[7][4], r13)
			r13 = fma(r8, W[6][3], r11)
			r8 = (1.0 / r5)
			r5 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[8][2], r14)
			r14 = fma(r10, W[6][4], r13)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[9][3], r12)
			r12 = fma(r7, W[8][3], r9)
			r9 = (r14 * r8)
			r14 = (r10 + W[11][4])
			r10 = (r5 + W[9][4])
			r5 = (r12 + W[8][4])
			r12 = (r9 * r14)
			r4 = r5
			r3 = r10
			r1 = r12
			r2 = r14
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

