-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__grain.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r8 = A.ScaleAttr[2]
			r9 = floor(r7)
			r7 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r12 = A.ScaleAttr[4]
			r13 = (r5 * 2.0)
			r14 = floor(r13)
			r13 = (r2 * 2.0)
			r15 = (r9 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = floor(r13)
			r13 = (r9 > 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r17 = (r3 >= 1)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r16)
			r16 = (r17 + r9)
			r9 = (r14 < 0.0)
			r17 = (r9 and 1.0 or 0.0)
			r9 = (r14 > 0.0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = (r2 + r5)
			r19 = (r15 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r3 >= 0)
			r3 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r17)
			r17 = (r19 + r14)
			r19 = (r15 > 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = fma(r13, 0.45999997854232788, 0.54000002145767212)
			r14 = fma(r13, 0.45999997854232788, 0.54000002145767212)
			r13 = (r4 + r5)
			r21 = (r4 + r2)
			r22 = fma(r9, 0.5, (-0.5))
			r9 = (0.0 - r20)
			r20 = (r9 + r15)
			r15 = (0.0 - r3)
			r9 = fma(r18, r15, r3)
			r15 = fma(r13, 0.5, (-0.5))
			r13 = fma(r21, 0.5, (-0.5))
			r21 = fma(r3, (-0.54000002145767212), 0.54000002145767212)
			r23 = (r22 * 0)
			r22 = fma(r3, (-0.54000002145767212), 0.54000002145767212)
			r3 = (r15 * 0)
			r15 = (r13 * 0)
			r13 = fma(r23, 2.0, 0)
			r23 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r26 = fma(r14, r9, r22)
			r14 = (r17 * 0)
			r17 = (r16 * 1)
			r16 = fma(r15, 2.0, 0)
			r15 = fma(r3, 2.0, 0)
			r3 = fma(r19, r9, r21)
			r19 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r22 = fma(r18, 1, r26)
			r26 = (r20 * 1)
			r20 = (r1 + D[2][4])
			r27 = A.EmtMat2Attr[1]
			r28 = A.EmtMat2Attr[2]
			r29 = A.EmtMat2Attr[3]
			r30 = fma(r18, 1, r3)
			r18 = A.EmtMat1Attr[1]
			r3 = A.EmtMat1Attr[2]
			r31 = A.EmtMat1Attr[3]
			r32 = (r22 * r8)
			r22 = (r16 * r26)
			r8 = (r13 * r14)
			r33 = (r26 * r7)
			r26 = (r17 * r11)
			r34 = (r6 * r30)
			r30 = A.EmtMat0Attr[1]
			r6 = A.EmtMat0Attr[2]
			r35 = A.EmtMat0Attr[3]
			r36 = (r14 * r10)
			r14 = fma(r22, (-2.0), r16)
			r16 = fma(r8, (-2.0), r13)
			r13 = (r20 * r20)
			r8 = fma(r33, (-2.0), r7)
			r33 = fma(r26, (-2.0), r11)
			r26 = fma(r36, (-2.0), r10)
			r10 = (r5 + (-0.5))
			r5 = (r15 * r17)
			r17 = (r13 * 0.00019999999494757503)
			r13 = (r17 * 0.5)
			r36 = (r13 * 0)
			r13 = (r17 * 0.5)
			r11 = (r13 * 1)
			r13 = (r17 * 0.5)
			r17 = (r13 * 0)
			r13 = fma(r20, r23, r36)
			r23 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r20, r24, r11)
			r11 = fma(r5, (-2.0), r15)
			r15 = fma(r10, 6.2831840515136719, r33)
			r33 = fma(r13, r12, r19)
			r13 = fma(r23, 0, r8)
			r8 = fma(r4, 0, r26)
			r4 = fma(r20, r25, r17)
			r20 = fma(r2, r12, r21)
			r2 = fma(r11, r1, r15)
			r15 = (r33 * r30)
			r30 = fma(r14, r1, r13)
			r14 = fma(r16, r1, r8)
			r1 = (r33 * r18)
			r18 = fma(r4, r12, r9)
			r9 = (r33 * r27)
			r33 = fma(r20, r6, r15)
			r6 = cos(r30)
			r15 = sin(r30)
			r30 = fma(r20, r3, r1)
			r1 = sin(r14)
			r3 = cos(r14)
			K[11] = (r34 * D[3][2])
			r34 = cos(r2)
			r14 = fma(r18, r35, r33)
			r35 = fma(r20, r28, r9)
			r9 = sin(r2)
			K[13] = (r32 * D[3][3])
			r32 = fma(r18, r31, r30)
			K[12] = (r14 + D[4][4])
			r14 = fma(r18, r29, r35)
			r18 = (r6 * r1)
			r35 = (r15 * r1)
			K[7] = (r32 + D[5][4])
			r32 = (0.0 - W[17][1])
			r1 = (K[12] + r32)
			K[18] = (r34 * r6)
			r32 = (r6 * r3)
			r6 = (r15 * r3)
			K[15] = (r34 * r3)
			K[14] = (0.0 - r9)
			r3 = (0.0 - W[17][2])
			r29 = (K[7] + r3)
			r3 = (r1 * r1)
			K[10] = (r14 + D[6][4])
			K[9] = (r34 * r15)
			K[8] = fma(r9, r32, r35)
			r35 = fma(r29, r29, r3)
			r29 = (0.0 - W[17][3])
			r3 = (K[10] + r29)
			r29 = (0.0 - r18)
			K[16] = fma(r9, r6, r29)
			r9 = fma(r3, r3, r35)
			r35 = sqrt(r9)
			r9 = mn(r35, 1)
			K[17] = (r9 * 1)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[11] * r5)
			r5 = (K[13] * r8)
			r8 = (r5 * K[14])
			r7 = fma(r9, K[15], r8)
			r8 = (r5 * K[18])
			r6 = (r5 * K[9])
			r5 = (0.0 + r7)
			r7 = fma(r9, K[8], r8)
			r8 = fma(r9, K[16], r6)
			r6 = (0.0 + r7)
			r7 = (r5 * W[12][1])
			r9 = (r5 * W[13][1])
			r10 = (0.0 + r8)
			r8 = (r5 * W[14][1])
			r5 = fma(r6, W[12][2], r7)
			r7 = fma(r6, W[13][2], r9)
			r9 = fma(r6, W[14][2], r8)
			r8 = fma(r10, W[12][3], r5)
			r5 = fma(r10, W[13][3], r7)
			r7 = fma(r10, W[14][3], r9)
			r10 = (r8 + W[12][4])
			r8 = (r5 + W[13][4])
			r5 = (r7 + W[14][4])
			r7 = fma(r10, K[17], K[12])
			r10 = fma(r8, K[17], K[7])
			r8 = (r7 * W[0][1])
			r9 = (r7 * W[1][1])
			r6 = fma(r5, K[17], K[10])
			r5 = (r7 * W[2][1])
			r11 = (r7 * W[8][1])
			r12 = fma(r10, W[0][2], r8)
			r8 = fma(r10, W[1][2], r9)
			r9 = fma(r10, W[2][2], r5)
			r5 = (r7 * W[3][1])
			r13 = fma(r10, W[8][2], r11)
			r11 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[1][3], r8)
			r8 = fma(r6, W[2][3], r9)
			r9 = fma(r10, W[3][2], r5)
			r5 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = fma(r6, W[3][3], r9)
			r9 = (r5 * W[7][1])
			r14 = (r12 + (-0.20000000298023224))
			r12 = (r8 + W[3][4])
			r8 = fma(r11, W[7][2], r9)
			r9 = (r5 * W[6][1])
			r5 = (r7 * W[9][1])
			r15 = fma(r14, W[7][3], r8)
			r8 = fma(r11, W[6][2], r9)
			r11 = (r7 * W[11][1])
			r7 = fma(r12, W[7][4], r15)
			r15 = fma(r14, W[6][3], r8)
			r14 = (1.0 / r7)
			r7 = fma(r10, W[11][2], r11)
			r11 = fma(r10, W[9][2], r5)
			r5 = fma(r12, W[6][4], r15)
			r15 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r13)
			r6 = (r5 * r14)
			r14 = (r15 + W[11][4])
			r15 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r11 = (r14 * r6)
			r3 = r7
			r2 = r15
			r1 = r11
			r4 = r14
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

